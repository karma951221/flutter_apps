import 'dart:async';
import 'dart:convert';

import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

import '../../diary/entity/diary_entry.dart';
import '../../diary/repository/diary_repository.dart';
import '../chat_history_settings.dart';
import '../chat_connection.dart';
import '../chat_model.dart';
import '../chat_model_catalog.dart';
import '../chat_model_rules.dart';
import '../chat_settings.dart';
import '../chat_usage_log.dart';
import '../entity/conversation.dart';
import '../entity/wiki_note.dart';
import '../repository/chat_history_repository.dart';
import '../repository/wiki_repository.dart';
import '../tool/tool_result.dart';
import '../tool/wiki_tools.dart';
import '../wiki/wiki_index.dart';
import 'chat_model_choice.dart';
import 'chat_session.dart';

part 'wiki_distiller.freezed.dart';

/// [WikiDistiller.distill] 의 결과. toString 은 [WikiCandidate] 의 것이라 글을 담지 않는다.
@freezed
sealed class WikiDistillResult with _$WikiDistillResult {
  /// 걸러진 후보(0~8개). 0 개면 화면이 "남길 내용이 없어요".
  const factory WikiDistillResult.candidates(List<WikiCandidate> candidates) =
      WikiDistillCandidates;

  /// 키 없음 · 잘못된 키 · 네트워크 등 — 물어보기와 같은 실패 종류.
  const factory WikiDistillResult.failed(ChatFailure failure) =
      WikiDistillFailed;

  /// 응답을 JSON 후보로 읽지 못함 → "정리하지 못했어요".
  const factory WikiDistillResult.unparsable() = WikiDistillUnparsable;

  /// [WikiDistiller.cancel] 로 멈췄다. 화면은 아무것도 알리지 않는다.
  const factory WikiDistillResult.cancelled() = WikiDistillCancelled;
}

/// [위키로 정리](D6) — 저장된 대화에서 위키 후보를 뽑는 요청.
///
/// 세션과 따로 돈다(W4) — 세션의 세대 · busy 를 건드리지 않고 원문 키를 직접 읽는다.
/// 대화는 user 메시지 하나의 글로 묶는다(W5). 일기 도구는 싣지 않고 read_wiki 만.
/// 후보 본문의 링크는 이 대화의 근거 일기 · 지금 있는 메모만 남긴다.
@lazySingleton
class WikiDistiller {
  WikiDistiller(
    this._registry,
    this._settings,
    this._choice,
    this._historySettings,
    this._history,
    this._wiki,
    this._wikiTools,
    this._diary,
    this._usage,
    this._ids,
    this._clock, {
    ChatModelCatalog? catalog,
  }) : _catalog = catalog;

  final ChatModelRegistry _registry;
  final ChatSettings _settings;
  final ChatModelChoice _choice;
  final ChatHistorySettings _historySettings;
  final ChatHistoryRepository _history;
  final WikiRepository _wiki;
  final WikiTools _wikiTools;
  final DiaryRepository _diary;
  final ChatUsageLog _usage;
  final IdGenerator _ids;
  final Clock _clock;

  /// 자동 기억이 연결 벤더의 초안 모델을 고를 때 쓴다. null(테스트)이면 지금 모델.
  final ChatModelCatalog? _catalog;

  static const maxCandidates = 8;

  /// 자동 기억 한 번의 후보 상한.
  static const maxMemoryCandidates = 4;
  static const maxRounds = 4;

  /// 진행 중인 요청들. [cancel] 이 모두 끊는다.
  final _runs = <_Run>{};

  /// 진행 중인 정리 요청을 **모두** 멈춘다(정리 요청을 내는 화면은 하나뿐이라 고르지 않는다).
  /// 그 [distill] 들은 cancelled 로 끝나고, 모델 구독을 끊어 HTTP 를 닫는다(어댑터 몫).
  void cancel() {
    for (final run in [..._runs]) {
      run.cancel();
    }
  }

  /// [target] 은 지금 고른 벤더 · 모델(D6). 없으면 연결 벤더와 [ChatModelChoice.currentModel].
  Future<WikiDistillResult> distill({
    required String conversationId,
    ChatTarget? target,
  }) async {
    final run = _Run();
    _runs.add(run);
    try {
      return await _distill(conversationId, target, run);
    } on ChatModelException catch (e) {
      if (run.cancelled) return const WikiDistillResult.cancelled();
      var failure = chatFailureOf(e.kind, e.detail);
      logChatError('wiki', e.detail, failure: failure);
      final key = run.apiKey;
      final model = run.model;
      if (failure == ChatFailure.invalidKey && key != null) {
        _recordInvalidKey(key);
      } else if (failure == ChatFailure.modelUnavailable && model != null) {
        // 세션과 같이 — 목록을 다시 받아 지금 모델이 바뀌었으면 다시 누르면 된다.
        final replaced = await _recoverFromUnavailable(model);
        if (run.cancelled) return const WikiDistillResult.cancelled();
        if (replaced) failure = ChatFailure.modelReplaced;
      }
      return WikiDistillResult.failed(failure);
    } catch (_) {
      if (run.cancelled) return const WikiDistillResult.cancelled();
      return const WikiDistillResult.failed(ChatFailure.unknown);
    } finally {
      _runs.remove(run);
    }
  }

  Future<WikiDistillResult> _distill(
    String conversationId,
    ChatTarget? requested,
    _Run run,
  ) async {
    const cancelled = WikiDistillResult.cancelled();
    final apiKey = await _settings.apiKey();
    if (run.cancelled) return cancelled;
    if (apiKey == null) {
      return const WikiDistillResult.failed(ChatFailure.noKey);
    }
    // 연결된 벤더가 아닌 target 에는 키를 보내지 않는다 — 그 벤더의 키가 없다.
    if (requested != null && requested.vendor != _settings.connectedVendor) {
      return const WikiDistillResult.failed(ChatFailure.noKey);
    }
    final target = requested ?? _currentTarget();
    if (target == null) {
      return const WikiDistillResult.failed(ChatFailure.noModels);
    }
    run
      ..apiKey = apiKey
      ..model = target.model;

    final turns = await _history.turns(conversationId);
    if (run.cancelled) return cancelled;
    final recent = turns.length > ChatSession.resumeTurns
        ? turns.sublist(turns.length - ChatSession.resumeTurns)
        : turns;
    if (recent.isEmpty) return const WikiDistillResult.candidates([]);
    final payload = await _turnsPayload(recent, const []);
    if (run.cancelled) return cancelled;
    return _request(
      apiKey: apiKey,
      target: target,
      run: run,
      userText: payload.text,
      allowedEntryIds: payload.entryIds,
      instruction: _instruction,
      forgotten: const [],
      purpose: ChatUsagePurpose.wikiDistill,
      fastMode: _choice.fastModeOn,
      limit: maxCandidates,
    );
  }

  /// 대화 자동 기억(2026-11-21) — [fresh] 턴에서 오래 쓸 사실만 뽑는다. 연결 벤더의 **초안 모델**로
  /// 보내고 사용량은 autoMemory 로 남긴다. [earlier] 는 이미 정리한 앞 턴(참고만).
  /// [forgotten] 은 사용자가 지운 자동 메모 제목 — 다시 만들지 말라고 알린다.
  /// [cancel] 은 이 요청을 멈추지 않는다(수동 정리 시트의 것만). 던지지 않는다.
  Future<WikiDistillResult> memorize({
    required List<ChatTurnRecord> fresh,
    List<ChatTurnRecord> earlier = const [],
    List<String> forgotten = const [],
  }) {
    final recent = fresh.length > ChatSession.resumeTurns
        ? fresh.sublist(fresh.length - ChatSession.resumeTurns)
        : fresh;
    return _memoryRequest(
      purpose: ChatUsagePurpose.autoMemory,
      payload: () async =>
          recent.isEmpty ? null : await _turnsPayload(recent, earlier),
      instruction: _memoryInstruction,
      forgotten: forgotten,
      limit: maxMemoryCandidates,
    );
  }

  /// 일기 자동 기억(2026-12-16) — [entries] 에서 오래 쓸 사실 · 취향만 뽑는다. [memorize] 와 같이
  /// 초안 모델로 보내고 사용량은 diaryMemory 로 남긴다. 본문의 일기 링크는 [entries] 의 id 만 남긴다.
  /// 던지지 않는다.
  Future<WikiDistillResult> memorizeDiary({
    required List<DiaryEntry> entries,
    List<String> forgotten = const [],
  }) => _memoryRequest(
    purpose: ChatUsagePurpose.diaryMemory,
    payload: () async => entries.isEmpty ? null : _diaryPayload(entries),
    instruction: _diaryInstruction,
    forgotten: forgotten,
    limit: maxMemoryCandidates,
  );

  /// '내 취향' 프로필(2026-12-16) — [material](위키 메모 · 기기 안에서 센 기록 모음)로 프로필 메모
  /// 하나를 쓴다. 후보는 하나(제목은 부르는 쪽이 정한다). 링크는 [noteIds] 메모 · [entryIds] 일기만
  /// 남긴다. 본문을 직접 실으니 read_wiki 는 주지 않는다. 사용량은 tasteProfile. 던지지 않는다.
  Future<WikiDistillResult> profileTaste({
    required String material,
    required Set<int> noteIds,
    Set<String> entryIds = const {},
  }) => _memoryRequest(
    purpose: ChatUsagePurpose.tasteProfile,
    payload: () async => material.trim().isEmpty
        ? null
        : (text: material, entryIds: entryIds),
    instruction: _tasteInstruction,
    forgotten: const [],
    limit: 1,
    readWiki: false,
    allowedNoteIds: noteIds,
  );

  /// 자동 기억 요청(대화 · 일기 · 취향 프로필) — 연결 벤더의 **초안 모델**로 보낸다.
  /// [payload] 가 null 이면 보내지 않고 빈 후보. [cancel] 은 이 요청을 멈추지 않는다.
  Future<WikiDistillResult> _memoryRequest({
    required ChatUsagePurpose purpose,
    required Future<({String text, Set<String> entryIds})?> Function() payload,
    required String instruction,
    required List<String> forgotten,
    required int limit,
    bool readWiki = true,
    Set<int>? allowedNoteIds,
  }) async {
    final run = _Run();
    try {
      final apiKey = await _settings.apiKey();
      final vendor = _settings.connectedVendor;
      if (apiKey == null || vendor == null) {
        return const WikiDistillResult.failed(ChatFailure.noKey);
      }
      final catalog = _catalog;
      final model = catalog == null
          ? _choice.currentModel
          : draftModelOf(
              vendor,
              catalog.vendor == vendor ? catalog.models : const <ModelInfo>[],
            );
      if (model == null) {
        return const WikiDistillResult.failed(ChatFailure.noModels);
      }
      final body = await payload();
      if (body == null) return const WikiDistillResult.candidates([]);
      run
        ..apiKey = apiKey
        ..model = model;
      return await _request(
        apiKey: apiKey,
        target: (vendor: vendor, model: model),
        run: run,
        userText: body.text,
        allowedEntryIds: body.entryIds,
        instruction: instruction,
        forgotten: forgotten,
        purpose: purpose,
        fastMode: false,
        limit: limit,
        readWiki: readWiki,
        allowedNoteIds: allowedNoteIds,
      );
    } on ChatModelException catch (e) {
      final failure = chatFailureOf(e.kind, e.detail);
      logChatError('memory', e.detail, failure: failure);
      final key = run.apiKey;
      if (failure == ChatFailure.invalidKey && key != null) {
        _recordInvalidKey(key);
      }
      return WikiDistillResult.failed(failure);
    } catch (_) {
      return const WikiDistillResult.failed(ChatFailure.unknown);
    }
  }

  /// 대화 턴을 user 글로 묶는다. 근거 일기 id 는 살아 있는 것만(날짜를 붙여) 싣고 링크로 남긴다.
  Future<({String text, Set<String> entryIds})> _turnsPayload(
    List<ChatTurnRecord> fresh,
    List<ChatTurnRecord> earlier,
  ) async {
    final dates = <String, String?>{};
    for (final turn in [...earlier, ...fresh]) {
      for (final id in turn.citedEntryIds) {
        if (!dates.containsKey(id)) dates[id] = await _diaryDate(id);
      }
    }
    return (
      text: _conversationText(fresh, earlier, dates),
      entryIds: {
        for (final MapEntry(:key, :value) in dates.entries)
          if (value != null) key,
      },
    );
  }

  /// 일기들을 user 글로 묶는다 — 한 편마다 id · 날짜 · 장소 · 태그 · 본문.
  static ({String text, Set<String> entryIds}) _diaryPayload(
    List<DiaryEntry> entries,
  ) {
    final blocks = [
      for (final e in entries)
        [
          '<entry id="${e.id}" date="${_day.format(e.occurredAt)}">',
          if (e.location?.placeName case final place?
              when place.trim().isNotEmpty)
            '장소: ${place.trim()}',
          if (e.tags.isNotEmpty) '태그: ${e.tags.map((t) => '#$t').join(' ')}',
          e.body.trim(),
          '</entry>',
        ].join('\n'),
    ];
    return (
      text: '아래 일기에서 위키 후보를 뽑아라.\n\n<diary>\n${blocks.join('\n\n')}\n</diary>',
      entryIds: {for (final e in entries) e.id},
    );
  }

  /// [userText] 를 user 메시지 하나로 보낸다. 후보 본문의 일기 링크는 [allowedEntryIds] 만,
  /// 메모 링크는 지금 있는 메모(주면 [allowedNoteIds] 안에서만) 만 남긴다.
  Future<WikiDistillResult> _request({
    required String apiKey,
    required ChatTarget target,
    required _Run run,
    required String userText,
    required Set<String> allowedEntryIds,
    required String instruction,
    required List<String> forgotten,
    required ChatUsagePurpose purpose,
    required bool fastMode,
    required int limit,
    bool readWiki = true,
    Set<int>? allowedNoteIds,
  }) async {
    const cancelled = WikiDistillResult.cancelled();
    final notes = await _wiki.all();
    if (run.cancelled) return cancelled;
    final index = buildWikiIndex(notes, _historySettings.wikiIndexSize);
    final noteIds = {
      for (final n in notes)
        if (allowedNoteIds == null || allowedNoteIds.contains(n.id)) n.id,
    };

    final model = _registry.of(target.vendor);
    final system = _systemPrompt(index, instruction, forgotten);
    final tools = notes.isEmpty || !readWiki
        ? const <ToolSpec>[]
        : const [WikiTools.spec];
    final messages = <ChatMessage>[ChatMessage.user(userText)];
    final questionKey = _ids.newId();

    for (var round = 1; round <= maxRounds; round++) {
      final request = ModelRequest(
        apiKey: apiKey,
        model: target.model,
        fastMode: fastMode,
        system: system,
        messages: List.unmodifiable(messages),
        tools: tools,
        // 정리는 대화 글만 근거로 — 웹 검색을 붙이지 않는다.
        webSearch: false,
      );
      final done = await _round(model, request, run, (event) {
        _recordUsage(
          questionKey,
          round,
          target,
          fastMode,
          index,
          event,
          purpose,
        );
      });
      if (run.cancelled) return cancelled;
      if (done == null) {
        throw const ChatModelException(ChatModelErrorKind.network);
      }
      messages.add(done.message);
      switch (done.stop) {
        case StopKind.toolUse:
          final results = <ToolResultPart>[];
          for (final part in done.message.parts) {
            if (part is! ToolCallPart) continue;
            final result = part.name == WikiTools.readWikiName
                ? await _readWiki(part.input)
                : const ToolResult(
                    json: '{"error":"unknown_tool"}',
                    isError: true,
                  );
            results.add(
              ToolResultPart(
                callId: part.id,
                json: result.json,
                isError: result.isError,
              ),
            );
          }
          if (run.cancelled) return cancelled;
          messages.add(ChatMessage.toolResults(results));
        case StopKind.pauseTurn:
          // 서버 도구를 싣지 않아 오지 않는다 — 와도 그 턴을 덧붙여 이어 보낸다.
          continue;
        case StopKind.refusal:
          return const WikiDistillResult.failed(ChatFailure.refused);
        case StopKind.endTurn || StopKind.maxTokens || StopKind.other:
          final text = done.message.parts
              .whereType<TextPart>()
              .map((p) => p.text)
              .join();
          return _parse(text, allowedEntryIds, noteIds, limit);
      }
    }
    return const WikiDistillResult.failed(ChatFailure.tooManySteps);
  }

  /// 키 상태를 invalid 로(§7.3). 기다리지 않고 오류를 삼킨다. 그 사이 키를 바꿨으면
  /// setKeyStatus 가 남기지 않는다([forKey]).
  void _recordInvalidKey(String usedKey) {
    unawaited(
      Future.sync(
        () => _settings.setKeyStatus(ChatKeyStatus.invalid, forKey: usedKey),
      ).catchError((Object _) {}),
    );
  }

  /// 던지지 않는다 — 갱신이 실패하면 false.
  Future<bool> _recoverFromUnavailable(String model) async {
    try {
      return await _choice.recoverFromUnavailable(model);
    } catch (_) {
      return false;
    }
  }

  ChatTarget? _currentTarget() {
    final vendor = _settings.connectedVendor;
    final model = _choice.currentModel;
    if (vendor == null || model == null) return null;
    return (vendor: vendor, model: model);
  }

  /// 라운드 하나. 완료 이벤트(없으면 null)를 돌려준다. [run] 을 멈추면 구독을 끊고 null.
  Future<ModelCompleted?> _round(
    ChatModel model,
    ModelRequest request,
    _Run run,
    void Function(ModelCompleted event) onCompleted,
  ) {
    final completer = Completer<ModelCompleted?>();
    ModelCompleted? done;
    final sub = model
        .stream(request)
        .listen(
          (event) {
            if (event is ModelCompleted) {
              done = event;
              // 받는 즉시 — 청구된 라운드는 뒤가 실패해도 남는다.
              onCompleted(event);
            }
          },
          onError: (Object e, StackTrace s) {
            if (!completer.isCompleted) completer.completeError(e, s);
          },
          onDone: () {
            if (!completer.isCompleted) completer.complete(done);
          },
          cancelOnError: true,
        );
    run.onCancel = () {
      sub.cancel().ignore();
      if (!completer.isCompleted) completer.complete(null);
    };
    return completer.future.whenComplete(() => run.onCancel = null);
  }

  Future<ToolResult> _readWiki(Map<String, Object?> input) async {
    try {
      return await _wikiTools.readWiki(input);
    } catch (_) {
      return const ToolResult(json: '{"error":"tool_failed"}', isError: true);
    }
  }

  /// 살아 있는 일기의 날짜(yyyy-MM-dd). 없거나 휴지통이거나 읽기 실패면 null.
  Future<String?> _diaryDate(String entryId) async {
    try {
      return switch (await _diary.entry(entryId)) {
        Ok(:final value) when !value.isTrashed => _day.format(value.occurredAt),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }

  static final _day = DateFormat('yyyy-MM-dd');

  static String _conversationText(
    List<ChatTurnRecord> turns,
    List<ChatTurnRecord> earlier,
    Map<String, String?> dates,
  ) {
    String text(List<ChatTurnRecord> list) =>
        [for (final turn in list) _turnText(turn, dates)].join('\n\n');
    final before = earlier.isEmpty
        ? ''
        : '<earlier>\n${text(earlier)}\n</earlier>\n\n';
    return '아래 대화에서 위키 후보를 뽑아라.\n\n'
        '$before<conversation>\n${text(turns)}\n</conversation>';
  }

  static String _turnText(ChatTurnRecord turn, Map<String, String?> dates) {
    final answer = turn.stopped
        ? '${turn.answer}\n${ChatSession.stoppedNote}'
        : turn.answer;
    final cited = [
      for (final id in {...turn.citedEntryIds})
        if (dates[id] case final date?) '$id($date)',
    ];
    return '질문: ${turn.question}\n답: $answer'
        '${cited.isEmpty ? '' : '\n[근거 일기: ${cited.join(', ')}]'}';
  }

  static const _instruction =
      '너는 사용자의 개인 기록 앱 Life Log 의 위키 정리 도우미다.\n'
      '이 대화에서 앞으로도 쓸 사용자에 대한 사실만 후보로 뽑는다. '
      '이미 있는 메모를 고쳐야 하면 read_wiki 로 읽고 update 후보로, '
      '관련된 메모가 있으면 본문에 [[id]] 를, 근거가 된 일기가 있으면 [[일기:id]] 를 넣는다. '
      '위에 적힌 근거 일기 id 만 쓴다. 일기 문장을 옮겨 적지 않는다. 없으면 빈 목록.\n'
      '출력은 아래 형식의 JSON 하나만, 다른 글 없이:\n'
      '$_outputFormat';

  static const _outputFormat =
      '{"candidates":[{"action":"new"|"update","id":<update 일 때 메모 id>,'
      '"title":"…","summary":"한 줄","body":"…"}]}';

  /// 자동 기억의 지시. 확인 없이 위키에 들어가므로 수동 정리보다 좁게 남긴다.
  static const _memoryInstruction =
      '너는 사용자의 개인 기록 앱 Life Log 의 기억 정리 도우미다. 사용자가 도우미와 나눈 '
      '대화에서, 다음 대화에서도 도움이 될 **사용자에 대한 오래 쓸 정보**만 위키 메모로 남긴다. '
      '남긴 메모는 확인 없이 위키에 저장된다.\n'
      '남길 것: 사용자에 대한 사실(가족 · 일 · 건강 · 사는 곳 · 가진 것 등), 취향 · 선호 · '
      '싫어하는 것, 진행 중인 일 · 계획 · 목표, 사용자가 내린 결정과 그 이유.\n'
      '버릴 것: 인사 · 잡담, 일반 지식 질문과 그 답, 한 번 쓰고 말 질문(계산 · 번역 · 오늘 날씨 등), '
      '사용자가 받아들이지 않은 도우미의 제안, 위키에 이미 같은 내용이 있는 것. 애매하면 남기지 않는다.\n'
      '색인에 같은 주제의 메모가 있으면 새로 만들지 말고 read_wiki 로 읽은 뒤 update 후보로 합친다 — '
      '기존 내용을 지우지 말고 고치거나 더한 전체 본문을 쓴다.\n'
      '메모 하나는 주제 하나. 제목은 짧은 명사구, 본문은 사실을 짧은 문장 몇 줄로, 필요하면 알게 된 날짜를 적는다. '
      '근거가 된 일기가 있으면 [[일기:id]] 를, 관련 메모가 있으면 [[id]] 를 넣는다(대화에 적힌 근거 일기 id 만).\n'
      '<earlier> 는 이미 정리한 앞부분이라 참고만 하고, <conversation> 에서만 뽑는다. '
      '남길 것이 없으면 빈 목록. 최대 4개.\n'
      '출력은 아래 형식의 JSON 하나만, 다른 글 없이:\n'
      '$_outputFormat';

  /// 일기 자동 기억의 지시. 대화 자동 기억처럼 확인 없이 들어가므로 좁게 남긴다.
  static const _diaryInstruction =
      '너는 사용자의 개인 기록 앱 Life Log 의 기억 정리 도우미다. 사용자가 쓴 일기에서, 앞으로 '
      '대화에서도 도움이 될 **사용자에 대한 오래 쓸 정보**만 위키 메모로 남긴다. '
      '남긴 메모는 확인 없이 위키에 저장된다.\n'
      '남길 것: 취향 · 선호 · 싫어하는 것(음식 · 장소 · 활동 · 물건 등), 자주 하는 일 · 습관 · 생활 패턴, '
      '사람 · 관계, 진행 중인 일 · 계획 · 목표, 건강 · 일 · 사는 곳 같은 사실.\n'
      '버릴 것: 그날 한 번의 일과 그대로(무엇을 먹었다 · 어디 갔다 한 줄), 감정의 순간 기록, '
      '위키에 이미 같은 내용이 있는 것. 여러 날에 되풀이되거나 사용자가 분명히 말한 것만 남기고, '
      '애매하면 남기지 않는다. 일기 문장을 길게 옮겨 적지 않는다.\n'
      '색인에 같은 주제의 메모가 있으면 새로 만들지 말고 read_wiki 로 읽은 뒤 update 후보로 합친다 — '
      '기존 내용을 지우지 말고 고치거나 더한 전체 본문을 쓴다.\n'
      '메모 하나는 주제 하나. 제목은 짧은 명사구, 본문은 사실을 짧은 문장 몇 줄로. '
      '각 사실 끝에 근거 일기를 [[일기:id]] 로 단다(아래 <entry> 의 id 만).\n'
      '남길 것이 없으면 빈 목록. 최대 4개.\n'
      '출력은 아래 형식의 JSON 하나만, 다른 글 없이:\n'
      '$_outputFormat';

  /// 취향 프로필의 지시. 메모 하나를 통째로 다시 쓴다.
  static const _tasteInstruction =
      '너는 사용자의 개인 기록 앱 Life Log 의 취향 정리 도우미다. 아래 자료(위키 메모 · 기기에서 센 기록 '
      '모음)만 근거로 사용자의 취향 프로필 메모 하나를 쓴다. 자료에 없는 것을 짐작해 채우지 않는다.\n'
      '본문은 다음 절 순서로, 근거가 있는 절만 쓴다: 음식 · 장소 · 활동 · 생활 패턴 · 관심사. '
      '절 제목은 "[음식]" 처럼 한 줄에 쓰고(마크다운 없이), 아래에 "- " 로 시작하는 짧은 줄 몇 개. '
      '절 사이는 빈 줄 하나. 줄 끝에 근거를 링크로 단다 — 위키 메모는 '
      '[[id]], 일기는 [[일기:id]](자료에 적힌 id 만). 기록 모음에서 온 줄은 링크 없이 "(기록)" 을 붙인다.\n'
      'summary 는 사용자의 취향을 한 줄로. 쓸 자료가 거의 없으면 빈 목록.\n'
      '출력은 아래 형식의 JSON 하나만, 다른 글 없이(candidates 는 action "new" 하나):\n'
      '$_outputFormat';

  /// 날짜 줄은 맨 끝.
  String _systemPrompt(
    WikiIndex index,
    String instruction,
    List<String> forgotten,
  ) {
    final lines = index.lines.isEmpty ? '(아직 메모 없음)' : index.lines;
    final gone = forgotten.isEmpty
        ? ''
        : '사용자가 지운 주제(같은 주제를 다시 만들지 않는다): '
              '${forgotten.join(' · ')}\n';
    return '$instruction\n'
        '지금 위키 색인(id · 제목 · 한 줄 요약):\n'
        '<wiki_index>\n$lines\n</wiki_index>\n'
        '$gone'
        '오늘은 ${_day.format(_clock.now())} 이다.';
  }

  /// 모양이 어긋난 링크를 링크 글자로 맞춘다 — `[[일기: x]]` · 전각 콜론 · `[[ 3 ]]`.
  static final _looseDiaryLink = RegExp(
    r'\[\[\s*일기\s*[:：]\s*([^\s\[\]]+)\s*\]\]',
  );
  static final _looseNoteLink = RegExp(r'\[\[\s+(\d+)\s*\]\]|\[\[(\d+)\s+\]\]');

  static String _normalizeLinks(String body) => body
      .replaceAllMapped(_looseDiaryLink, (m) => wikiDiaryLinkText(m[1]!))
      .replaceAllMapped(_looseNoteLink, (m) => '[[${m[1] ?? m[2]}]]');

  static WikiDistillResult _parse(
    String text,
    Set<String> allowedEntryIds,
    Set<int> noteIds,
    int limit,
  ) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end < start) return const WikiDistillResult.unparsable();
    final Object? decoded;
    try {
      decoded = jsonDecode(text.substring(start, end + 1));
    } on FormatException {
      return const WikiDistillResult.unparsable();
    }
    if (decoded is! Map || decoded['candidates'] is! List) {
      return const WikiDistillResult.unparsable();
    }
    bool keep(WikiLink link) => switch (link) {
      WikiDiaryLink(:final entryId) => allowedEntryIds.contains(entryId),
      WikiNoteLink(:final id) => noteIds.contains(id),
    };
    final candidates = <WikiCandidate>[];
    for (final item in decoded['candidates'] as List) {
      if (candidates.length >= limit) break;
      if (item is! Map) continue;
      final title = item['title'];
      final summary = item['summary'];
      if (title is! String || title.trim().isEmpty) continue;
      if (summary is! String || summary.trim().isEmpty) continue;
      final rawBody = item['body'];
      final body = stripWikiLinks(
        _normalizeLinks(rawBody is String ? rawBody : ''),
        keep,
      );
      final id = _intOf(item['id']);
      candidates.add(
        item['action'] == 'update' && id != null && noteIds.contains(id)
            ? WikiCandidate.update(
                id: id,
                title: title,
                summary: summary,
                body: body,
              )
            : WikiCandidate.create(title: title, summary: summary, body: body),
      );
    }
    return WikiDistillResult.candidates(candidates);
  }

  static int? _intOf(Object? raw) => switch (raw) {
    int value => value,
    double value when value.isFinite && value == value.truncateToDouble() =>
      value.toInt(),
    String value => int.tryParse(value.trim()),
    _ => null,
  };

  /// 라운드 하나의 사용량. 기다리지 않고 오류를 삼킨다(core P10).
  void _recordUsage(
    String questionKey,
    int round,
    ChatTarget target,
    bool fastMode,
    WikiIndex index,
    ModelCompleted event,
    ChatUsagePurpose purpose,
  ) {
    final usage = event.usage;
    if (usage == null) return;
    final record = ChatUsageRecord(
      at: _clock.now(),
      questionKey: questionKey,
      vendor: target.vendor,
      model: target.model,
      fastMode: fastMode,
      purpose: purpose,
      round: round,
      temporary: false,
      inputTokens: usage.inputTokens,
      outputTokens: usage.outputTokens,
      cacheReadTokens: usage.cacheReadTokens,
      cacheWriteTokens: usage.cacheWriteTokens,
      reasoningTokens: usage.reasoningTokens,
      wikiIndexNotes: index.includedIds.length,
      wikiIndexChars: index.chars,
      readWikiCalls: event.message.parts
          .whereType<ToolCallPart>()
          .where((p) => p.name == WikiTools.readWikiName)
          .length,
    );
    unawaited(
      Future.sync(() => _usage.record(record)).catchError((Object _) {}),
    );
  }
}

/// 진행 중인 [WikiDistiller.distill] 하나.
class _Run {
  bool cancelled = false;

  /// 이 요청이 쓴 키 · 모델. 오류 처리(키 상태 · 모델 복구)가 쓴다. 어디에도 싣지 않는다.
  String? apiKey;
  String? model;

  /// 진행 중인 라운드의 구독 끊기.
  void Function()? onCancel;

  void cancel() {
    cancelled = true;
    onCancel?.call();
  }
}
