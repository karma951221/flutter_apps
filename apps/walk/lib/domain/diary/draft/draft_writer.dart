import 'dart:async';

import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../chat/attachment/chat_attachment.dart';
import '../../chat/chat_connection.dart';
import '../../chat/chat_model.dart';
import '../../chat/chat_model_catalog.dart';
import '../../chat/chat_model_rules.dart';
import '../../chat/chat_settings.dart';
import '../../chat/chat_usage_log.dart';
import '../../chat/chat_vendor.dart';
import '../../chat/tool/chat_image_source.dart';
import '../../chat/tool/tool_result.dart';
import '../../chat/usecase/chat_session.dart';
import '../entity/entry_media.dart';
import 'draft_context.dart';
import 'draft_length.dart';
import 'draft_prompt.dart';
import 'draft_style.dart';
import 'draft_tags.dart';

part 'draft_writer.freezed.dart';

/// [DraftWriter.write] 가 흘리는 이벤트. 글을 담으므로 생성 toString 을 끈다.
/// 멈추기는 구독을 끊는 것이다 — 따로 이벤트가 없다.
@Freezed(toStringOverride: false)
sealed class DraftEvent with _$DraftEvent {
  /// 글 조각(받은 그대로). 이어 붙이면 지금까지의 글.
  const factory DraftEvent.delta(String text) = DraftDelta;

  /// 앞뒤 공백을 뺀 전체 초안. 마지막 이벤트.
  /// [tags] 는 해시태그 자동 달기로 끝 줄에서 뗀 태그(정규화됨, 끈 요청 · 태그 줄이 없으면 빈 목록).
  const factory DraftEvent.done(
    String text, {
    @Default(<String>[]) List<String> tags,
  }) = DraftDone;

  /// 키 없음 · 잘못된 키 · 네트워크 · 거절 · 빈 응답 등 — 물어보기와 같은 실패 종류. 마지막 이벤트.
  /// [detail] 은 화면에 작게 보일 진단(상태 코드 · 벤더 오류 · 잘라 가린 메시지).
  const factory DraftEvent.failed(
    ChatFailure failure, {
    ChatErrorDetail? detail,
  }) = DraftFailed;

  /// 연결 벤더로의 전송 동의가 없다 — 요청하지 않았다. 마지막 이벤트.
  const factory DraftEvent.needsConsent() = DraftNeedsConsent;

  @override
  String toString() => switch (this) {
    DraftDelta(:final text) => 'DraftEvent.delta(length: ${text.length})',
    DraftDone(:final text, :final tags) =>
      'DraftEvent.done(length: ${text.length}, tags: ${tags.length})',
    DraftFailed(:final failure, :final detail) =>
      'DraftEvent.failed($failure${detail == null ? '' : ', ${detail.stage.name}'})',
    DraftNeedsConsent() => 'DraftEvent.needsConsent()',
  };
}

/// ✨ 를 눌렀을 때 바로 쓸지, 안내 · 동의를 먼저 보일지 — 키 · 동의 상태.
@freezed
sealed class DraftAvailability with _$DraftAvailability {
  /// 키가 없다(또는 읽지 못했다) — 물어보기 설정으로 안내한다.
  const factory DraftAvailability.noKey() = DraftNoKey;

  /// [vendor] 로의 전송 동의가 없다 — 한 번 묻고 기록한다.
  const factory DraftAvailability.needsConsent(ChatVendor vendor) =
      DraftConsentNeeded;

  /// [vendor] 로 보낼 수 있다.
  const factory DraftAvailability.ready(ChatVendor vendor) = DraftReady;
}

/// 메모 · 맥락(· 사진)으로 일기 초안을 쓴다(스펙 2026-11-15 §4).
///
/// [WikiDistiller] 처럼 세션과 따로 돈다 — 원문 키를 직접 읽고 연결 벤더의 **초안 모델**
/// ([draftModelOf], 물어보기에서 고른 모델이 아니다)로 보낸다. 도구 · 웹 검색 · 생각 없이 한 라운드,
/// 출력은 [maxOutputTokens] 까지.
@lazySingleton
class DraftWriter {
  DraftWriter(
    this._registry,
    this._settings,
    this._catalog,
    this._images,
    this._usage,
    this._ids,
    this._clock,
  );

  final ChatModelRegistry _registry;
  final ChatSettings _settings;
  final ChatModelCatalog _catalog;
  final ChatImageSource _images;
  final ChatUsageLog _usage;
  final IdGenerator _ids;
  final Clock _clock;

  /// 켜도 이만큼만 붙인다.
  static const maxPhotos = 4;

  /// 초안 한 번의 출력 토큰 상한(길이 규칙 최대 6문장 · 태그 줄에 넉넉히).
  static const maxOutputTokens = 600;

  /// 자주 쓴 태그를 이보다 오래 기다리지 않는다 — 못 읽으면 태그 없이 보낸다.
  static const frequentTagsTimeout = Duration(seconds: 2);

  /// 키 · 동의 상태. 던지지 않는다 — 키 저장소를 읽지 못하면 noKey.
  Future<DraftAvailability> availability() async {
    final bool hasKey;
    try {
      hasKey = await _settings.hasApiKey();
    } catch (_) {
      return const DraftAvailability.noKey();
    }
    final vendor = _settings.connectedVendor;
    if (!hasKey || vendor == null) return const DraftAvailability.noKey();
    if (_settings.draftConsentedVendor != vendor) {
      return DraftAvailability.needsConsent(vendor);
    }
    return DraftAvailability.ready(vendor);
  }

  /// 연결 벤더의 초안 모델. 모델 목록이 그 벤더 것이 아니면 상수. 연결이 없으면 null.
  String? get draftModel {
    final vendor = _settings.connectedVendor;
    if (vendor == null) return null;
    final models = _catalog.vendor == vendor ? _catalog.models : <ModelInfo>[];
    return draftModelOf(vendor, models);
  }

  /// 초안 모델이 사진을 볼 수 있는가(모델 목록의 이미지 지원). 연결이 없으면 true.
  bool get canSeePhotos {
    final model = draftModel;
    return model == null || _catalog.supportsImages(model);
  }

  /// 초안을 쓴다. 글 조각([DraftDelta])을 흘리고 [DraftDone] · [DraftFailed] ·
  /// [DraftNeedsConsent] 중 하나로 끝난다. 던지지 않는다. 구독을 끊으면 요청도 끊는다.
  ///
  /// [includePhotos] 이고 초안 모델이 사진을 볼 수 있으면 [photos] 중 사진 앞 [maxPhotos] 장을
  /// 줄인 JPEG 로 붙인다. 아니면 읽지도 않는다. [polish] 면 메모(= 지금 글)를 새 사실 없이 다듬는다.
  ///
  /// [autoTags] 면 끝 줄에 해시태그를 달게 하고, 받은 글에서 그 줄을 떼어 [DraftDone.tags] 로 낸다
  /// (조각에서도 끝의 태그 줄은 가린다). [frequentTags] 가 주는 자주 쓴 태그를 먼저 쓰게 한다 —
  /// 실패하거나 [frequentTagsTimeout] 안에 오지 않으면 없이 보낸다.
  Stream<DraftEvent> write(
    DraftContext context, {
    required DraftStyle style,
    List<EntryMedia> photos = const [],
    bool includePhotos = false,
    bool polish = false,
    bool autoTags = false,
    Future<List<String>> Function()? frequentTags,
  }) async* {
    final String? apiKey;
    try {
      apiKey = await _settings.apiKey();
    } catch (_) {
      yield const DraftEvent.failed(ChatFailure.noKey);
      return;
    }
    final vendor = _settings.connectedVendor;
    final modelId = draftModel;
    if (apiKey == null || vendor == null || modelId == null) {
      yield const DraftEvent.failed(ChatFailure.noKey);
      return;
    }
    if (_settings.draftConsentedVendor != vendor) {
      yield const DraftEvent.needsConsent();
      return;
    }

    final frequent = autoTags && frequentTags != null
        ? await _frequent(frequentTags)
        : const <String>[];
    final attachments = includePhotos && canSeePhotos
        ? await _attachments(photos)
        : const <ChatAttachment>[];
    final request = ModelRequest(
      apiKey: apiKey,
      model: modelId,
      system: DraftPrompt.system(
        style: style,
        length: DraftLength.of(
          memo: context.memo,
          photoCount: context.photoCount,
        ),
        withPhotos: attachments.isNotEmpty,
        polish: polish,
        autoTags: autoTags,
        memo: context.memo,
        locale: context.locale,
      ),
      messages: [
        ChatMessage.user(
          DraftPrompt.user(context, frequentTags: frequent),
          attachments: attachments,
        ),
      ],
      tools: const [],
      maxOutputTokens: maxOutputTokens,
      thinking: false,
    );

    // yield* 라야 구독을 끊을 때 모델 스트림(HTTP)도 바로 끊긴다 — await for 는 다음 yield 까지 기다린다.
    yield* _registry
        .of(vendor)
        .stream(request)
        .transform(
          _DraftEvents(
            this,
            apiKey,
            vendor,
            modelId,
            _ids.newId(),
            autoTags: autoTags,
          ),
        );
  }

  static Future<List<String>> _frequent(
    Future<List<String>> Function() read,
  ) async {
    try {
      final names = await read().timeout(frequentTagsTimeout);
      return [
        for (final n in names.take(DraftTags.frequentLimit))
          if (n.trim().isNotEmpty) n.trim(),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<List<ChatAttachment>> _attachments(List<EntryMedia> media) async {
    final result = <ChatAttachment>[];
    final photos = media.where((m) => m.kind == MediaKind.photo);
    for (final photo in photos.take(maxPhotos)) {
      final ToolImage? image;
      try {
        image = await _images.load(photo);
      } catch (_) {
        continue;
      }
      if (image == null) continue;
      result.add(
        ChatAttachment.image(
          name: 'photo-${result.length + 1}.jpg',
          mediaType: image.mediaType,
          bytes: image.bytes,
        ),
      );
    }
    return result;
  }

  void _recordInvalidKey(String usedKey) {
    unawaited(
      Future.sync(
        () => _settings.setKeyStatus(ChatKeyStatus.invalid, forKey: usedKey),
      ).catchError((Object _) {}),
    );
  }

  /// 기다리지 않고 오류를 삼킨다.
  void _recordUsage(
    String questionKey,
    ChatVendor vendor,
    String model,
    ModelCompleted event,
  ) {
    final usage = event.usage;
    if (usage == null) return;
    final record = ChatUsageRecord(
      at: _clock.now(),
      questionKey: questionKey,
      vendor: vendor,
      model: model,
      fastMode: false,
      purpose: ChatUsagePurpose.diaryDraft,
      round: 1,
      temporary: false,
      inputTokens: usage.inputTokens,
      outputTokens: usage.outputTokens,
      cacheReadTokens: usage.cacheReadTokens,
      cacheWriteTokens: usage.cacheWriteTokens,
      reasoningTokens: usage.reasoningTokens,
    );
    unawaited(
      Future.sync(() => _usage.record(record)).catchError((Object _) {}),
    );
  }
}

/// 모델 이벤트 → 초안 이벤트. 끝(완료 · 오류 · 완료 없는 끝)에서 마지막 이벤트 하나를 낸다.
class _DraftEvents extends StreamTransformerBase<ModelEvent, DraftEvent> {
  _DraftEvents(
    this._writer,
    this._apiKey,
    this._vendor,
    this._model,
    this._questionKey, {
    required this.autoTags,
  });

  final bool autoTags;
  final DraftWriter _writer;
  final String _apiKey;
  final ChatVendor _vendor;
  final String _model;
  final String _questionKey;

  @override
  Stream<DraftEvent> bind(Stream<ModelEvent> stream) {
    ModelCompleted? done;
    var finished = false;
    final received = StringBuffer();
    var shown = 0;
    return stream.transform(
      StreamTransformer.fromHandlers(
        handleData: (event, sink) {
          if (finished) return;
          switch (event) {
            case ModelTextDelta(:final text) when text.isNotEmpty:
              if (!autoTags) {
                sink.add(DraftEvent.delta(text));
                break;
              }
              // 끝의 태그 줄은 가린다 — 보인 글은 늘 받은 글의 앞부분이라 그 뒤만 흘린다
              // (가렸던 줄이 본문이었으면 다음 줄이 올 때 함께 나온다).
              received.write(text);
              final visible = DraftTags.visible(received.toString());
              if (visible.length > shown) {
                sink.add(DraftEvent.delta(visible.substring(shown)));
                shown = visible.length;
              }
            case ModelCompleted():
              done = event;
              _writer._recordUsage(_questionKey, _vendor, _model, event);
            default:
              break;
          }
        },
        handleError: (error, _, sink) {
          if (finished) return;
          finished = true;
          var failure = ChatFailure.unknown;
          ChatErrorDetail? detail;
          if (error is ChatModelException) {
            detail = error.detail;
            failure = chatFailureOf(error.kind, detail);
            if (failure == ChatFailure.invalidKey) {
              _writer._recordInvalidKey(_apiKey);
            }
          } else {
            detail = chatErrorDetailOf(
              ChatErrorStage.internal,
              message: error.runtimeType.toString(),
            );
          }
          logChatError('draft', detail, failure: failure);
          sink
            ..add(DraftEvent.failed(failure, detail: detail))
            ..close();
        },
        handleDone: (sink) {
          if (!finished) {
            finished = true;
            final last = _last(done, autoTags: autoTags);
            if (last case DraftFailed(:final failure, :final detail)) {
              logChatError('draft', detail, failure: failure);
            }
            sink.add(last);
          }
          sink.close();
        },
      ),
    );
  }

  static DraftEvent _last(ModelCompleted? done, {required bool autoTags}) {
    if (done == null) {
      return const DraftEvent.failed(
        ChatFailure.network,
        detail: ChatErrorDetail(
          stage: ChatErrorStage.stream,
          message: 'stream ended without a completion event',
        ),
      );
    }
    if (done.stop == StopKind.refusal) {
      return const DraftEvent.failed(ChatFailure.refused);
    }
    final text = done.message.parts
        .whereType<TextPart>()
        .map((p) => p.text)
        .join()
        .trim();
    if (autoTags) {
      final (:body, :tags) = DraftTags.split(text);
      if (body.isNotEmpty) return DraftEvent.done(body, tags: tags);
    } else if (text.isNotEmpty) {
      return DraftEvent.done(text);
    }
    // 빈 답 — 멈춘 까닭(stop)과 받은 조각 종류 · 출력 토큰으로 원인을 가늠한다.
    final kinds = {
      for (final p in done.message.parts)
        switch (p) {
          TextPart() => 'text',
          ToolCallPart() => 'tool',
        },
    };
    return DraftEvent.failed(
      ChatFailure.unknown,
      detail: chatErrorDetailOf(
        ChatErrorStage.empty,
        message:
            'stop: ${done.stop.name}, parts: ${done.message.parts.length}'
            '${kinds.isEmpty ? '' : ' $kinds'}'
            '${done.usage == null ? '' : ', output tokens: ${done.usage!.outputTokens}'}',
      ),
    );
  }
}
