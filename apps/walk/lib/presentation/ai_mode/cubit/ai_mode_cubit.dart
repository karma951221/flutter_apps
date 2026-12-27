import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/ai_action/ai_action.dart';
import '../../../domain/ai_action/ai_action_changes.dart';
import '../../../domain/chat/chat_history_settings.dart';
import '../../../domain/diary/ai_action/ai_diary_access.dart';
import '../../../domain/chat/chat_settings.dart';
import '../../../domain/chat/usecase/chat_model_choice.dart';
import '../../../domain/chat/usecase/chat_session.dart';
import 'ai_mode_state.dart';

/// AI 모드(스펙 2026-12-18 §3). 화면 아래 입력 줄로 AI 에게 일을 시킨다.
///
/// 물어보기 탭과 따로 둔 [ChatSession](앱 조작 도구가 실린 임시 대화)을 쓴다. 닫으면 대화를 비운다 —
/// 되돌리기는 열려 있는 동안만.
class AiModeCubit extends Cubit<AiModeState> {
  AiModeCubit(
    this._session,
    this._settings,
    this._choice, {
    ChatHistorySettings? history,
    AiDiaryAccess? diaryAccess,
    AiActionChanges? sharedChanges,
  }) : _history = history,
       _diaryAccess = diaryAccess,
       _shared = sharedChanges,
       super(const AiModeState());

  /// 질문 하나의 최대 글자 수(보이는 글자 기준). 입력 칸과 말로 하기가 여기서 자른다.
  static const maxQuestionLength = 2000;

  final ChatSession _session;
  final ChatSettings _settings;
  final ChatModelChoice _choice;

  /// [내 기록 참고] 선택(물어보기와 같은 값). null(테스트)이면 켬.
  final ChatHistorySettings? _history;

  /// 앱 전체 변화 알림(물어보기 탭과 같이 쓴다). null(테스트)이면 [changes] 로만.
  final AiActionChanges? _shared;

  void _notify(AiActionArea area) {
    _changes.add(area);
    _shared?.notify(area);
  }

  /// 일기 잠금이 풀렸는가. 잠긴 동안은 [내 기록 참고]를 켜 두었어도 기록 도구(일기 찾기 등)를 싣지 않는다.
  /// null(테스트)이면 풀린 것으로 본다.
  final AiDiaryAccess? _diaryAccess;

  StreamSubscription<ChatEvent>? _sub;

  /// AI 가 바꾼(또는 되돌린) 기능. 저장소 변화를 듣지 않는 화면(알람 목록)을 셸이 다시 읽게 한다.
  final _changes = StreamController<AiActionArea>.broadcast();
  Stream<AiActionArea> get changes => _changes.stream;

  /// ＋ 로 열었을 때 [직접 쓰기] — 지금까지의 작성 화면을 연다.
  Future<void> Function()? _writeDirectly;

  /// 입력 줄을 띄우고 키 · 동의를 확인한다.
  Future<void> open() async {
    if (state.open) return;
    emit(state.copyWith(open: true, access: AiModeAccess.checking));
    await _check();
  }

  /// 기능의 ＋ 에서 AI 먼저(스펙 §3). 키가 없으면 열지 않고 false — 부른 쪽이 작성 화면을 연다.
  /// 열면 [entry] 안내를 보이고, [직접 쓰기]가 [writeDirectly] 로 작성 화면을 연다.
  Future<bool> openFor(
    AiModeEntry entry,
    Future<void> Function() writeDirectly,
  ) async {
    bool hasKey;
    try {
      hasKey = await _settings.hasApiKey();
    } on Object {
      hasKey = false;
    }
    if (!hasKey || isClosed) return false;
    _writeDirectly = writeDirectly;
    emit(
      state.copyWith(open: true, access: AiModeAccess.checking, entry: entry),
    );
    await _check();
    return true;
  }

  /// [직접 쓰기] — 줄을 닫고 작성 화면을 연다.
  Future<void> writeDirectly() async {
    final open = _writeDirectly;
    await dismiss();
    await open?.call();
  }

  /// 셸이 키를 연결하고 돌아왔을 때처럼 다시 확인한다.
  Future<void> recheck() async {
    if (state.open) await _check();
  }

  Future<void> _check() async {
    bool hasKey;
    try {
      hasKey = await _settings.hasApiKey();
    } on Object {
      hasKey = false;
    }
    if (isClosed || !state.open) return;
    final connected = _settings.connectedVendor;
    final access = switch ((hasKey, _settings.consentedVendor)) {
      (false, _) => AiModeAccess.noKey,
      (_, final consented) when consented == null || consented != connected =>
        AiModeAccess.needsConsent,
      _ => AiModeAccess.ready,
    };
    emit(state.copyWith(access: access, vendor: connected));
    // 모델 목록을 한 번도 받지 못했으면 지금 받아 둔다 — 못 받으면 보낼 때 noModels 로 알린다.
    if (access == AiModeAccess.ready && _choice.currentModel == null) {
      try {
        await _choice.refresh();
      } on Object {
        // 보낼 때 알린다.
      }
    }
  }

  /// 연결된 벤더로 보내는 데 동의한다(물어보기와 같은 동의).
  Future<void> consent() async {
    final vendor = state.vendor;
    if (vendor == null) return;
    await _settings.setConsented(vendor);
    await _check();
  }

  /// [text] 를 보낸다. [screen] 은 지금 보는 화면 한 줄(모델이 "이거" 를 풀 때 쓴다).
  void send(String text, {String? screen}) {
    final question = text.trim();
    if (question.isEmpty ||
        state.running ||
        state.access != AiModeAccess.ready) {
      return;
    }
    _session.useRecords =
        (_history?.useRecords ?? true) && (_diaryAccess?.unlocked ?? true);
    final where = [
      if (screen != null) '지금 화면: $screen',
      // ＋(새로 만들기)로 연 첫 질문 — 모델이 무엇을 만들려는지 안다.
      if (state.turns.isEmpty)
        if (state.entry case final entry?)
          switch (entry) {
            AiModeEntry.event => '새 일정 ＋ 로 열었다',
            AiModeEntry.alarm => '새 알람 ＋ 로 열었다',
            AiModeEntry.diary => '새 일기 ＋ 로 열었다',
            AiModeEntry.gift => '주고받기 새 기록 ＋ 로 열었다',
          },
    ];
    final prompt = where.isEmpty
        ? question
        : '[${where.join(' · ')}]\n$question';
    final Stream<ChatEvent> events;
    try {
      events = _session.ask(prompt);
    } on Object {
      return;
    }
    emit(
      state.copyWith(
        turns: [
          ...state.turns,
          AiModeTurn(question: question, running: true),
        ],
      ),
    );
    _sub = events.listen(_onEvent, onDone: _onDone);
  }

  /// 답을 멈춘다. 이미 저장한 것은 카드로 남는다.
  void stop() {
    if (!state.running) return;
    _session.stop();
    unawaited(_sub?.cancel());
    _sub = null;
    _updateLast((t) => t.copyWith(running: false));
  }

  /// 입력 줄을 닫는다. 대화 · 카드는 비운다.
  Future<void> dismiss() async {
    if (!state.open) return;
    _session.stop();
    final sub = _sub;
    _sub = null;
    _session.reset(temporary: true);
    _writeDirectly = null;
    emit(const AiModeState());
    await sub?.cancel();
  }

  void toggleExpanded() => emit(state.copyWith(expanded: !state.expanded));

  /// 카드 [callId] 를 되돌린다.
  Future<void> undo(String callId) async {
    final card = _card(callId);
    final undo = card?.receipt?.undo;
    if (card == null || undo == null || card.status != AiModeCardStatus.saved) {
      return;
    }
    _setStatus(callId, AiModeCardStatus.undoing);
    bool ok;
    try {
      ok = await undo();
    } on Object {
      ok = false;
    }
    if (isClosed) return;
    _setStatus(
      callId,
      ok ? AiModeCardStatus.undone : AiModeCardStatus.undoFailed,
    );
    if (ok) _notify(card.receipt!.area);
  }

  /// 확인 카드 [callId] 에 답한다.
  void confirm(String callId, bool approved) {
    if (_card(callId)?.status != AiModeCardStatus.confirming) return;
    _setStatus(
      callId,
      approved ? AiModeCardStatus.applying : AiModeCardStatus.declined,
    );
    _session.decide(callId, approved);
  }

  void consumeFormRequest() {
    if (state.formRequest != null) emit(state.copyWith(formRequest: null));
  }

  void _onEvent(ChatEvent event) {
    if (isClosed) return;
    switch (event) {
      case ChatText(:final delta):
        _updateLast((t) => t.copyWith(answer: t.answer + delta));
      case ChatActionDone(:final callId, :final receipt):
        _notify(receipt.area);
        _upsert(
          AiModeCard(
            callId: callId,
            status: AiModeCardStatus.saved,
            receipt: receipt,
            preview: _card(callId)?.preview,
          ),
        );
      case ChatActionConfirm(:final callId, :final preview):
        _upsert(
          AiModeCard(
            callId: callId,
            status: AiModeCardStatus.confirming,
            preview: preview,
          ),
        );
      case ChatToolFinished(:final callId):
        // 확인했는데 저장 결과(actionDone)가 오지 않았다 — 하지 못했다.
        if (_card(callId)?.status == AiModeCardStatus.applying) {
          _setStatus(callId, AiModeCardStatus.failed);
        }
      case ChatFormFillReady(:final draft):
        _updateLast((t) => t.copyWith(forms: [...t.forms, draft]));
      case ChatFinished():
        _updateLast((t) => t.copyWith(running: false));
        if (state.turns.lastOrNull?.forms.firstOrNull case final draft?) {
          emit(state.copyWith(formRequest: draft));
        }
      case ChatFailed(:final failure, :final detail):
        _updateLast(
          (t) => t.copyWith(running: false, failure: failure, detail: detail),
        );
        if (failure == ChatFailure.noKey) unawaited(_check());
      case ChatPhaseChanged() ||
          ChatProgressNote() ||
          ChatToolStarted() ||
          ChatApprovalRequested() ||
          ChatApprovalClosed() ||
          ChatRoundStarted():
        break;
    }
  }

  void _onDone() {
    _sub = null;
    if (!isClosed && state.running) {
      _updateLast((t) => t.copyWith(running: false));
    }
  }

  /// [callId] 의 카드 — 되돌리기는 지난 질문의 카드에도 할 수 있어 모든 질문에서 찾는다.
  AiModeCard? _card(String callId) {
    for (final t in state.turns) {
      for (final c in t.cards) {
        if (c.callId == callId) return c;
      }
    }
    return null;
  }

  void _upsert(AiModeCard card) => _updateLast(
    (t) => t.copyWith(
      cards: t.cards.any((c) => c.callId == card.callId)
          ? [
              for (final c in t.cards)
                if (c.callId == card.callId) card else c,
            ]
          : [...t.cards, card],
    ),
  );

  void _setStatus(String callId, AiModeCardStatus status) {
    emit(
      state.copyWith(
        turns: [
          for (final t in state.turns)
            t.copyWith(
              cards: [
                for (final c in t.cards)
                  c.callId == callId ? c.copyWith(status: status) : c,
              ],
            ),
        ],
      ),
    );
  }

  void _updateLast(AiModeTurn Function(AiModeTurn) update) {
    final last = state.turns.lastOrNull;
    if (last == null) return;
    emit(
      state.copyWith(
        turns: [
          ...state.turns.sublist(0, state.turns.length - 1),
          update(last),
        ],
      ),
    );
  }

  @override
  Future<void> close() async {
    _session.stop();
    await _sub?.cancel();
    await _changes.close();
    return super.close();
  }
}
