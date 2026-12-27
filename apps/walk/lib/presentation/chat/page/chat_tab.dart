import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/ai_action/speech_input.dart';
import '../../../domain/ai_action/speech_restorer.dart';
import '../../../domain/ai_action/ai_action_changes.dart';
import '../../../domain/chat/attachment/attachment_loader.dart';
import '../chat_back_controller.dart';
import '../../../domain/chat/attachment/chat_attachment.dart';
import '../../../domain/chat/chat_history_settings.dart';
import '../../../domain/chat/chat_settings.dart';
import '../../../domain/chat/chat_trace.dart';
import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/chat/entity/conversation.dart';
import '../../../domain/chat/memory/chat_memorizer.dart';
import '../../../domain/chat/persona/answer_feedback.dart';
import '../../../domain/chat/persona/answer_feedback_repository.dart';
import '../../../domain/chat/persona/persona_learner.dart';
import '../../../domain/chat/repository/chat_history_repository.dart';
import '../../../domain/chat/keyboard_insets.dart';
import '../../../domain/chat/secure_window.dart';
import '../../../domain/chat/usecase/chat_model_choice.dart';
import '../../../domain/chat/usecase/chat_session.dart';
import '../../../domain/chat/usecase/open_conversation.dart';
import '../../../domain/chat/chat_style_settings.dart';
import '../../../domain/chat/workspace/workspace.dart';
import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/repository/diary_repository.dart';
import '../../diary/page/diary_route.dart';
import '../../diary/viewer/story_viewer_page.dart';
import '../../lock/cubit/diary_lock_cubit.dart';
import '../../lock/cubit/diary_lock_state.dart';
import '../../lock/widget/diary_lock_gate.dart';
import '../../settings/open_settings.dart';
import '../attachment/attachment_notice_text.dart';
import '../attachment/chat_file_picker.dart';
import '../../shell/widget/feature_menu.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_progress.dart';
import '../cubit/chat_resume_cubit.dart';
import '../cubit/chat_state.dart';
import '../widget/answer_feedback_bar.dart';
import '../widget/bubble_actions_sheet.dart';
import '../widget/chat_bubble_view.dart';
import '../widget/chat_consent_view.dart';
import '../widget/dislike_reason_sheet.dart';
import '../widget/chat_examples.dart';
import '../widget/chat_input.dart';
import '../../ai_fill/ai_fill_chip.dart';
import '../widget/chat_jump_to_latest.dart';
import '../widget/chat_resume_card.dart';
import '../widget/chat_vendor_icon.dart';
import '../widget/chat_form_host.dart';
import '../widget/chat_settings_action.dart';
import '../widget/chat_settings_sheet.dart';
import '../widget/model_chip.dart';
import '../widget/model_picker_sheet.dart';
import '../widget/temporary_chat_banner.dart';
import '../wiki/cubit/wiki_edit_state.dart';
import '../wiki/open_wiki.dart';
import '../workspace/format/reveal_invisible.dart';
import '../workspace/open_workspace.dart';
import '../workspace/widget/write_approval_sheet.dart';
import '../chat_open_requests.dart';
import 'chat_history_page.dart';

/// 셸의 물어보기 탭: 무엇이든 묻는 채팅(웹 검색 포함). [내 기록 참고]를 켜면 일기 · 걸음 ·
/// 기상 기록 · 위키도 찾아본다.
///
/// 대화 내용은 일기에서 나오므로 [DiaryLockGate] 안쪽에 둔다 — 잠긴 동안 트리에 없다.
/// cubit 은 게이트 바깥(이 State)이 소유해 다시 잠겼다 풀려도 대화가 남는다.
/// 위에서 `DiaryLockCubit` 를 받는다(셸이 소유). 앱바는 [새 대화] · 대화 목록(아이콘) · 대화 설정 · ⋮.
/// ⋮ 는 위키 · 작업 폴더 · 임시 대화로 시작(키가 있을 때) · 물어보기 설정 · 앱 설정(잠긴 동안은
/// 앱 설정만)이고, 셸의 설정 cubit 아래에서 연다([openSettings]). 위키 정리는 자동 기억이 하고,
/// 지금 정리는 위키 화면 ⋮ 에 있다(2026-12-16). 셸이 [ChatOpenRequests] 로 보낸 대화 id 는 이 탭이
/// 연다(자동 기억 스낵바 → 위키 → [대화 보기]).
///
/// 저장된 대화로 돌아가는 길(QA 2026-12): 뒤로가기로 닫으면 [다시 열기] 스낵바
/// ([_closeConversation]), 첫 화면 아래에 1시간 안의 대화 이어가기 카드([ChatResumeCard]),
/// 앱바의 대화 목록 아이콘. [새 대화]는 일부러 누르는 것이고 곧 입력칸에 쓸 때라 입력칸을 가리는
/// 스낵바를 띄우지 않는다 — 닫은 대화는 이어가기 카드로 돌아간다.
///
/// 임시 대화가 열려 있고 탭이 보이는 동안 창 캡처를 막는다([SecureWindow]). 잠겨 있어도 ·
/// 위에 화면이 얹혀도 켠 채 둔다(스펙 §2).
///
/// 키 · 동의는 탭이 보이게 될 때와 위에 얹힌 화면(물어보기 설정 등)이 걷힐 때 다시 읽는다.
class ChatTab extends StatefulWidget {
  const ChatTab({
    required this.active,
    required this.onOpenSettings,
    this.back,
    super.key,
  });

  /// 셸에서 이 탭이 보이는지. 보이게 될 때 키 · 동의를 다시 읽는다.
  final bool active;

  /// 셸의 뒤로가기를 먼저 받는다([_ChatTabState._handleBack]).
  final ChatBackController? back;

  /// 키가 없을 때 · 키 문제로 답이 실패했을 때 [설정 열기] — 셸이 물어보기 설정 화면을 연다.
  final VoidCallback onOpenSettings;

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab>
    with RouteAware, WidgetsBindingObserver {
  /// 잠금 — 대화를 떠날 때 잠겨 있으면 자동 기억을 돌리지 않는다.
  DiaryLockCubit? _lock;

  late final _cubit = ChatCubit(
    getIt<ChatSession>(),
    getIt<ChatSettings>(),
    getIt<DiaryRepository>(),
    getIt<ChatTrace>(),
    getIt<ChatModelChoice>(),
    getIt<ChatHistoryRepository>(),
    getIt<OpenConversation>(),
    getIt<Clock>(),
    getIt<Workspace>(),
    getIt<AttachmentLoader>(),
    getIt<ChatFilePicker>(),
    historySettings: getIt<ChatHistorySettings>(),
    // 테스트 셸에는 없을 수 있다 — 없으면 자동 기억을 돌리지 않는다.
    memorizer: getIt.isRegistered<ChatMemorizer>()
        ? getIt<ChatMemorizer>()
        : null,
    feedback: getIt.isRegistered<AnswerFeedbackRepository>()
        ? getIt<AnswerFeedbackRepository>()
        : null,
    learner: getIt.isRegistered<PersonaLearner>()
        ? getIt<PersonaLearner>()
        : null,
    canMemorize: () => _lock?.state is LockUnlocked,
    actionChanges: getIt.isRegistered<AiActionChanges>()
        ? getIt<AiActionChanges>()
        : null,
  );

  late final _secure = getIt<SecureWindow>();

  /// 마지막으로 [SecureWindow] 에 보낸 값. 같은 값은 다시 보내지 않는다.
  bool _secureOn = false;

  /// 탭이 보이고 임시 대화일 때만 창 캡처를 막는다.
  void _syncSecure() {
    final want = widget.active && _cubit.state.temporary;
    if (want == _secureOn) return;
    _secureOn = want;
    unawaited(_secure.setSecure(want));
  }

  /// 앱바 [대화 목록]. 행을 고르면 그 대화를 연다. 잠금 아래 화면이다.
  Future<void> _openHistory() async {
    final id = await pushDiaryRoute<String>(
      context,
      page: (_) => const ChatHistoryPage(),
    );
    if (id != null && mounted) await _cubit.open(id);
  }

  /// ⋮ [위키]. 메모에서 [대화 보기]를 고르면 그 대화를 연다. 잠금 아래 화면이다.
  Future<void> _openWiki() async {
    final id = await openWikiPage(context);
    if (id != null && mounted) await _cubit.open(id);
  }

  /// ⋮ [작업 폴더]. [물어보기에 첨부]로 고른 파일은 다시 넣지 않게 상대 경로를 달아 입력칸에 담는다.
  /// 잠금 아래 화면이다.
  Future<void> _openWorkspace() async {
    final file = await openWorkspace(context);
    if (file == null || !mounted) return;
    final String absolute;
    try {
      absolute = await getIt<Workspace>().absolutePath(file.path);
    } on Object {
      // 그 사이 지워졌거나 경계 밖 — 조용히 사라지지 않게 알린다.
      if (mounted) {
        AppSnackBar.show(
          context,
          message: AppLocalizations.of(context).walkWorkspaceFileMissing,
          type: AppSnackBarType.warning,
        );
      }
      return;
    }
    if (!mounted) return;
    await _cubit.addFiles([
      PickedFile(
        name: file.name,
        path: absolute,
        sizeBytes: file.sizeBytes,
        workspacePath: file.path,
      ),
    ]);
  }

  /// 저장 스낵바의 [보기]. 말풍선은 목록에서 스크롤로 빠질 수 있어 탭의 context 로 연다.
  void _openSaved(String path) {
    if (mounted) unawaited(openWorkspaceFile(context, path));
  }

  /// 셸이 보낸 "이 대화를 열어 줘"([ChatOpenRequests]).
  StreamSubscription<String>? _openRequests;

  /// 다른 기능이 채워 연 새 대화([ChatSeed]) — 첫 질문을 보내 대화가 생기면 비운다.
  final _seed = ValueNotifier<ChatSeed?>(null);
  StreamSubscription<ChatSeed>? _seedRequests;

  Future<void> _applySeed(ChatSeed seed) async {
    _seed.value = seed;
    _cubit.newConversation();
    await _cubit.addFiles(seed.files);
  }

  /// 시드를 쓰는 동안 대화 id 가 생겼다 — 첫 질문의 답을 저장해 생긴 것이라 알리고 비운다. 다른 대화를
  /// 열면 그 전에 [ChatState.loading] 이 켜져 시드를 먼저 비운다.
  void _onSeedConversation(ChatState state) {
    final seed = _seed.value;
    final id = state.conversationId;
    if (seed == null || id == null) return;
    seed.onConversation?.call(id);
    _seed.value = null;
  }

  @override
  void initState() {
    super.initState();
    if (getIt.isRegistered<ChatOpenRequests>()) {
      final requests = getIt<ChatOpenRequests>();
      _openRequests = requests.requests.listen(
        (id) => unawaited(_cubit.open(id)),
      );
      _seedRequests = requests.seeds.listen((seed) {
        requests.takeSeed();
        unawaited(_applySeed(seed));
      });
      final pending = requests.takeSeed();
      if (pending != null) unawaited(_applySeed(pending));
    }
    widget.back?.attach(_handleBack);
    WidgetsBinding.instance.addObserver(this);
    // 보이지 않는 탭은 상태만 읽는다 — 키 확인(네트워크)은 탭이 보일 때.
    unawaited(_cubit.refresh(recheck: widget.active));
  }

  ModalRoute<void>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lock = context.read<DiaryLockCubit>();
    final route = ModalRoute.of(context);
    if (route != null && route != _route) {
      if (_route != null) appRouteObserver.unsubscribe(this);
      _route = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  /// 셸의 뒤로가기. 저장되는 대화를 보고 있으면 그 대화를 닫고 첫 화면(추천 질문)으로 간다 —
  /// [_closeConversation] 처럼 [다시 열기] 스낵바를 띄운다. 입력칸의 글 · 첨부는 [새 대화]처럼
  /// 그대로 남는다.
  ///
  /// 셸에 넘기는 경우(false): 잠겨 있음 · 첫 화면 · 읽는 중 · 답하는 중(끊지 않는다) · 임시 대화
  /// (저장되지 않아 닫으면 사라진다).
  bool _handleBack() {
    if (!widget.active) return false;
    if (context.read<DiaryLockCubit>().state is! LockUnlocked) return false;
    final state = _cubit.state;
    if (state.bubbles.isEmpty ||
        state.loading ||
        state.busy ||
        state.temporary) {
      return false;
    }
    _closeConversation();
    return true;
  }

  /// [다시 열기] 스낵바가 떠 있는 동안 닫은 대화 id.
  String? _reopenId;

  /// 뒤로가기. 지금 대화를 닫고 첫 화면으로 간다. 닫은 것이 저장된 대화(답하는 중 · 읽는 중 ·
  /// 임시 대화가 아님)면 '대화를 닫았어요 [다시 열기]' 스낵바를 띄운다 — 뒤로가기는 앱을 나가려다
  /// 눌리기도 해 바로 되돌릴 길을 둔다.
  void _closeConversation() {
    final state = _cubit.state;
    final closed = state.temporary || state.busy || state.loading
        ? null
        : state.conversationId;
    _cubit.newConversation();
    if (closed != null) _offerReopen(closed);
  }

  void _offerReopen(String id) {
    final l10n = AppLocalizations.of(context);
    _reopenId = id;
    final snack = AppSnackBar.show(
      context,
      message: l10n.walkChatClosedSnack,
      actionLabel: l10n.walkChatReopen,
      onAction: () => _reopen(id),
      // 되돌리기라 잠깐만 둔다(동작이 있으면 기본은 저절로 닫히지 않는다).
      persist: false,
    );
    unawaited(
      snack.closed.then((_) {
        if (_reopenId == id) _reopenId = null;
      }),
    );
  }

  /// 되돌리기 규칙: 닫은 뒤 첫 화면 그대로일 때만 다시 연다 — 탭이 보이고 풀려 있고, 새 질문을
  /// 보내지 않았고(말풍선 없음) 임시 대화 · 다른 대화로 옮기지 않았을 때. 그렇지 않으면 스낵바를
  /// 먼저 걷으므로([_hideReopenIfStale]) 누를 일이 거의 없지만, 걷히는 사이에 눌러도 아무것도 않는다.
  /// 입력칸의 글 · 첨부는 [ChatCubit.open] 이 건드리지 않아 그대로 남는다.
  void _reopen(String id) {
    if (!mounted || !_onStartScreen) return;
    _reopenId = null;
    unawaited(_cubit.open(id));
  }

  bool get _onStartScreen {
    final state = _cubit.state;
    return widget.active &&
        _lock?.state is LockUnlocked &&
        state.bubbles.isEmpty &&
        state.conversationId == null &&
        !state.temporary &&
        !state.loading &&
        !state.busy;
  }

  /// 첫 화면을 떠나면(새 질문 · 임시 대화 · 다른 대화 열기 · 탭 전환) [다시 열기] 스낵바를 걷는다.
  void _hideReopenIfStale() {
    if (_reopenId == null || _onStartScreen) return;
    _reopenId = null;
    // 스낵바는 입력 줄 위 영역([AppSnackBarArea])에 떴을 수 있다 — 그 영역의 messenger 로 걷는다.
    AppSnackBarArea.messengerFor(context).hideCurrentSnackBar();
  }

  @override
  void didUpdateWidget(ChatTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.back, widget.back)) {
      oldWidget.back?.detach(_handleBack);
      widget.back?.attach(_handleBack);
    }
    if (!oldWidget.active && widget.active) {
      unawaited(_cubit.refresh());
      // 보이지 않는 동안 세워진 "고른 모델이 없어져…" 알림은 보이게 될 때 한 번.
      // 빌드 중이라 다음 프레임에 띄운다.
      if (_cubit.state.selectionReplaced) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _showSelectionReplaced(),
        );
      }
    }
    if (oldWidget.active != widget.active) _syncSecure();
    // 탭을 떠나면 지금 대화를 자동 기억에 넘긴다.
    if (oldWidget.active && !widget.active) {
      _cubit.leave();
      _hideReopenIfStale();
    }
  }

  /// 앱이 백그라운드로 가면 지금 대화를 자동 기억에 넘긴다(잠기기 전에 본다).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (widget.active) _cubit.leave();
    }
  }

  /// "고른 모델이 없어져 추천 모델로 바꿨어요"(스펙 §6.3) — 탭이 보일 때만, 한 번.
  void _showSelectionReplaced() {
    if (!mounted || !widget.active || !_cubit.state.selectionReplaced) return;
    AppSnackBar.show(
      context,
      message: AppLocalizations.of(context).walkChatModelReplacedNotice,
      type: AppSnackBarType.warning,
    );
    _cubit.consumeSelectionReplaced();
  }

  /// 물어보기 설정(⋮ · [설정 열기] · 실패 말풍선 · 앱 설정)에서 키를 넣거나 지우고 돌아왔을 수 있다.
  /// 탭이 가려져 있으면 읽지 않는다 — 보이게 될 때 [didUpdateWidget] 이 읽는다.
  @override
  void didPopNext() {
    if (widget.active) unawaited(_cubit.refresh());
  }

  @override
  void dispose() {
    unawaited(_openRequests?.cancel());
    unawaited(_seedRequests?.cancel());
    _seed.dispose();
    widget.back?.detach(_handleBack);
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    if (_secureOn) unawaited(_secure.setSecure(false));
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unlocked = context.select<DiaryLockCubit, bool>(
      (c) => c.state is LockUnlocked,
    );
    return BlocProvider.value(
      value: _cubit,
      // 게이트 바깥 — 잠겨 있어도 임시 대화가 바뀌면 창 보안을 맞춘다.
      child: MultiBlocListener(
        listeners: [
          BlocListener<ChatCubit, ChatState>(
            listenWhen: (a, b) => a.temporary != b.temporary,
            listener: (_, _) => _syncSecure(),
          ),
          BlocListener<ChatCubit, ChatState>(
            listenWhen: (a, b) =>
                !a.selectionReplaced && b.selectionReplaced && widget.active,
            listener: (_, _) => _showSelectionReplaced(),
          ),
          BlocListener<ChatCubit, ChatState>(
            listenWhen: (_, _) => _reopenId != null,
            listener: (_, _) => _hideReopenIfStale(),
          ),
          BlocListener<ChatCubit, ChatState>(
            listenWhen: (a, b) =>
                _seed.value != null && a.conversationId != b.conversationId,
            listener: (_, state) => _onSeedConversation(state),
          ),
          BlocListener<ChatCubit, ChatState>(
            // 저장된 대화를 연다 — 시드는 그 대화와 상관없다.
            listenWhen: (a, b) =>
                _seed.value != null && !a.loading && b.loading,
            listener: (_, _) => _seed.value = null,
          ),
        ],
        child: Scaffold(
          appBar: AppBar(
            title: _ChatTitle(
              title: l10n.walkShellTabChat,
              showModel: unlocked,
            ),
            actions: [
              if (unlocked) ...[
                // 새 대화는 나타났다 사라진다 — 맨 앞에 둬 아이콘들의 자리가 흔들리지 않게.
                const _NewConversationAction(),
                _HistoryAction(onPressed: () => unawaited(_openHistory())),
                _SettingsAction(onOpenSettings: widget.onOpenSettings),
                _ChatMenu(
                  onWiki: () => unawaited(_openWiki()),
                  onWorkspace: () => unawaited(_openWorkspace()),
                  onTemporary: _cubit.startTemporary,
                ),
              ] else
                const FeatureMenu(
                  settings: SettingsTarget.chat,
                  showFeatureSettings: false,
                ),
            ],
          ),
          body: DiaryLockGate(
            dismissPopups: widget.active,
            child: RepositoryProvider<_SeedBox>.value(
              value: _SeedBox(_seed),
              child: _ChatBody(
                active: widget.active,
                onOpenSettings: widget.onOpenSettings,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 풀린 동안의 ⋮ — 위키 · 작업 폴더 · 임시 대화로 시작(쓸 수 있을 때) 아래에
/// 물어보기 설정 · 앱 설정. 대화 목록은 자주 찾아 앱바 아이콘([_HistoryAction])으로 뺐다.
class _ChatMenu extends StatelessWidget {
  const _ChatMenu({
    required this.onWiki,
    required this.onWorkspace,
    required this.onTemporary,
  });

  final VoidCallback onWiki;
  final VoidCallback onWorkspace;
  final VoidCallback onTemporary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ready = context.select<ChatCubit, bool>(
      (c) => c.state.access == ChatAccess.ready,
    );
    return FeatureMenu(
      settings: SettingsTarget.chat,
      entries: [
        if (ready)
          FeatureMenuEntry(
            key: const Key('chat-menu-wiki'),
            label: l10n.walkChatWikiTitle,
            icon: Icons.menu_book_outlined,
            onTap: onWiki,
          ),
        if (ready)
          FeatureMenuEntry(
            key: const Key('chat-menu-workspace'),
            label: l10n.walkWorkspaceTitle,
            icon: Icons.folder_outlined,
            onTap: onWorkspace,
          ),
        if (ready)
          FeatureMenuEntry(
            key: const Key('chat-menu-temporary'),
            label: l10n.walkChatTemporaryStart,
            icon: Icons.visibility_off_outlined,
            onTap: onTemporary,
          ),
      ],
    );
  }
}

/// 앱바 [대화 목록] 아이콘. 키 · 동의 전엔 고른 대화를 열어도 보이지 않는다 — 숨긴다.
class _HistoryAction extends StatelessWidget {
  const _HistoryAction({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ready = context.select<ChatCubit, bool>(
      (c) => c.state.access == ChatAccess.ready,
    );
    if (!ready) return const SizedBox.shrink();
    return IconButton(
      key: const Key('chat-history-action'),
      tooltip: AppLocalizations.of(context).walkChatHistoryTitle,
      icon: const Icon(Icons.history),
      onPressed: onPressed,
    );
  }
}

/// 앱바 [새 대화]. 대화가 있거나 임시 대화일 때만.
class _NewConversationAction extends StatelessWidget {
  const _NewConversationAction();

  @override
  Widget build(BuildContext context) {
    final show = context.select<ChatCubit, bool>(
      (c) =>
          c.state.access == ChatAccess.ready &&
          (c.state.bubbles.isNotEmpty || c.state.temporary),
    );
    if (!show) return const SizedBox.shrink();
    // 아이콘만으로는 뜻이 흐려(말풍선+더하기) 자주 쓰는 동작이라 글자 버튼으로 둔다.
    return AppButton.text(
      key: const Key('chat-new-conversation'),
      label: AppLocalizations.of(context).walkChatNewConversation,
      compact: true,
      onPressed: context.read<ChatCubit>().newConversation,
    );
  }
}

/// 앱바 제목. 풀린 동안 모델이 있으면 아래에 지금 모델 이름을 작게(빠른 출력이면 번개).
class _ChatTitle extends StatelessWidget {
  const _ChatTitle({required this.title, required this.showModel});

  final String title;

  /// false 면 제목만(잠긴 동안).
  final bool showModel;

  @override
  Widget build(BuildContext context) {
    final model = context.select<ChatCubit, ModelChipData?>(
      (c) => c.state.access == ChatAccess.ready ? c.state.model : null,
    );
    if (!showModel || model == null) return Text(title);
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                model.label,
                key: const Key('chat-model-subtitle'),
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (model.fastMode)
              Icon(Icons.bolt, size: style?.fontSize, color: style?.color),
          ],
        ),
      ],
    );
  }
}

/// 앱바 [대화 설정] → 대화 설정 시트(모델 · 내 기록 참고 · 물어보기 설정). 모델이 있을 때만.
/// 시트는 열려 있는 동안 상태를 따라 그린다 — 답이 끝나면 모델 · 스위치가 다시 켜진다.
class _SettingsAction extends StatelessWidget {
  const _SettingsAction({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  static Future<void> _open(
    BuildContext context,
    VoidCallback onOpenSettings,
  ) async {
    final cubit = context.read<ChatCubit>();
    await showAppSheet<void>(
      context: context,
      builder: (sheetContext) => BlocProvider.value(
        value: cubit,
        child: BlocBuilder<ChatCubit, ChatState>(
          buildWhen: (a, b) =>
              a.model != b.model ||
              a.useRecords != b.useRecords ||
              a.busy != b.busy,
          builder: (context, state) {
            final model = state.model;
            if (model == null) return const SizedBox.shrink();
            return ChatSettingsSheet(
              model: model,
              useRecords: state.useRecords,
              enabled: !state.busy,
              onPickModel: () => unawaited(_pickModel(context, cubit)),
              onUseRecordsChanged: (value) =>
                  unawaited(cubit.setUseRecords(value)),
              onOpenSettings: () {
                Navigator.of(sheetContext).pop();
                onOpenSettings();
              },
              style: getIt<ChatStyleSettings>(),
            );
          },
        ),
      ),
    );
  }

  /// 고르기 시트는 설정 시트 위에 열고, 닫으면 설정 시트로 돌아온다.
  static Future<void> _pickModel(BuildContext context, ChatCubit cubit) async {
    if (await ModelPickerSheet.show(context)) cubit.modelChanged();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.select<ChatCubit, ModelChipData?>(
      (c) => c.state.access == ChatAccess.ready ? c.state.model : null,
    );
    if (model == null) return const SizedBox.shrink();
    return ChatSettingsAction(
      vendor: model.vendor,
      hasNewer: model.hasNewer,
      onPressed: () => unawaited(_open(context, onOpenSettings)),
    );
  }
}

/// 테스트 전용 build 횟수. `assert` 안에서만 올린다 — 릴리스에서는 늘 0.
@visibleForTesting
abstract final class ChatTabDebug {
  /// 말풍선 항목(index → build 횟수).
  static final bubbleBuilds = <int, int>{};

  /// 입력칸 자리 build 횟수.
  static int inputBuilds = 0;

  static void reset() {
    bubbleBuilds.clear();
    inputBuilds = 0;
  }
}

/// 물어보기 본문. 한 [BlocBuilder] 로 다 그리지 않고 조각마다 필요한 값만 고른다(스펙 §4.1) —
/// 경과 초가 오를 때는 마지막 답 말풍선만, 글이 자랄 때도 그 말풍선만 다시 그린다.
class _ChatBody extends StatelessWidget {
  const _ChatBody({required this.active, required this.onOpenSettings});

  /// 탭이 보이는지 — 승인 시트는 보이는 탭에서만 띄운다.
  final bool active;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ChatCubit, ChatState>(
        // 글 없이 멈춰 질문을 입력칸에 되돌렸다(답하는 중이던 것만 — 보내지 못한 질문을
        // 되돌릴 때는 알리지 않는다).
        listenWhen: (a, b) =>
            a.busy && a.restoredDraft == null && b.restoredDraft != null,
        listener: (context, _) => AppSnackBar.show(
          context,
          message: AppLocalizations.of(context).walkChatStoppedSnack,
        ),
      ),
      BlocListener<ChatCubit, ChatState>(
        // 첨부하지 못한 파일 — 알리고 비운다.
        listenWhen: (a, b) =>
            b.attachmentNotice != null &&
            a.attachmentNotice != b.attachmentNotice,
        listener: (context, state) {
          AppSnackBar.show(
            context,
            message: attachmentNoticeText(
              AppLocalizations.of(context),
              state.attachmentNotice!,
            ),
            type: AppSnackBarType.warning,
          );
          context.read<ChatCubit>().consumeAttachmentNotice();
        },
      ),
      BlocListener<ChatCubit, ChatState>(
        // 승인한 쓰기가 끝났다 — 저장 · 고치기는 [열기], 지우기는 알리기만.
        listenWhen: (a, b) => b.savedFile != null && a.savedFile != b.savedFile,
        listener: (context, state) {
          final l10n = AppLocalizations.of(context);
          final saved = state.savedFile!;
          if (saved.deleted) {
            AppSnackBar.show(
              context,
              message: l10n.walkChatWriteDeleted,
              type: AppSnackBarType.success,
            );
          } else {
            final tab = context.findAncestorStateOfType<_ChatTabState>();
            AppSnackBar.show(
              context,
              message: l10n.walkChatWriteSaved(revealInvisible(saved.name)),
              type: AppSnackBarType.success,
              actionLabel: l10n.walkChatWriteOpen,
              onAction: () => tab?._openSaved(saved.path),
            );
          }
          context.read<ChatCubit>().consumeSavedFile();
        },
      ),
    ],
    child: _WriteApprovalHost(
      active: active,
      child: ChatFormHost(
        active: active,
        child: _AccessSwitch(onOpenSettings: onOpenSettings),
      ),
    ),
  );
}

/// 기다리는 쓰기([ChatState.pendingApproval])가 생기면 승인 시트를 띄우고, 다른 이유(멈춤 ·
/// 대화 전환 · 실패)로 사라지면 답하지 않고 닫는다. 밖 누름 · 뒤로는 거절.
///
/// 잠금 게이트 안쪽이라 잠기면 사라진다 — 게이트가 닫는 시트는 거절로 치지 않고, 풀려서 다시 생길 때
/// 아직 기다리고 있으면 다시 띄운다. 탭이 가려져 있으면 보이게 될 때 띄운다.
class _WriteApprovalHost extends StatefulWidget {
  const _WriteApprovalHost({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_WriteApprovalHost> createState() => _WriteApprovalHostState();
}

class _WriteApprovalHostState extends State<_WriteApprovalHost> {
  /// 띄운 시트의 callId 와 그 시트를 답 없이 닫는 신호.
  String? _shownCallId;
  ValueNotifier<bool>? _dismiss;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(_WriteApprovalHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }
  }

  @override
  void dispose() {
    _closeShown();
    super.dispose();
  }

  void _closeShown() {
    final dismiss = _dismiss;
    _shownCallId = null;
    _dismiss = null;
    if (dismiss == null) return;
    dismiss.value = true;
    // 시트가 신호를 받은 뒤에 버린다.
    WidgetsBinding.instance.addPostFrameCallback((_) => dismiss.dispose());
  }

  void _sync() {
    if (!mounted) return;
    final cubit = context.read<ChatCubit>();
    final pending = cubit.state.pendingApproval;
    if (_shownCallId != null && _shownCallId != pending?.callId) _closeShown();
    if (pending == null || !widget.active || _shownCallId != null) return;
    final callId = pending.callId;
    final dismiss = ValueNotifier(false);
    _shownCallId = callId;
    _dismiss = dismiss;
    // 시트가 답한 쓰기가 아직 기다리는 그 쓰기일 때만 큐빗에 넘긴다.
    void answered(VoidCallback decide) {
      if (_shownCallId == callId) {
        _shownCallId = null;
        _dismiss = null;
        WidgetsBinding.instance.addPostFrameCallback((_) => dismiss.dispose());
      }
      if (cubit.state.pendingApproval?.callId == callId) decide();
    }

    unawaited(
      showWriteApprovalSheet(
        context,
        plan: pending.plan,
        assistant: chatVendorName(
          AppLocalizations.of(context),
          cubit.state.vendor,
        ),
        dismiss: dismiss,
        onApprove: () => answered(cubit.approve),
        onDecline: () {
          // 잠금이 팝업을 닫았다 — 거절이 아니다. 풀리면 아직 기다리는 쓰기를 다시 띄운다.
          if (!mounted || context.read<DiaryLockCubit>().state is LockLocked) {
            if (_shownCallId == callId) _closeShown();
            return;
          }
          answered(cubit.decline);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<ChatCubit, ChatState>(
    listenWhen: (a, b) =>
        a.pendingApproval?.callId != b.pendingApproval?.callId,
    listener: (_, _) => _sync(),
    child: widget.child,
  );
}

/// 키 · 동의 · 모델 목록 상태로 갈래만 고른다.
class _AccessSwitch extends StatelessWidget {
  const _AccessSwitch({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final access = context.select<ChatCubit, ChatAccess>((c) => c.state.access);
    return switch (access) {
      ChatAccess.checking => const AppLoading(),
      ChatAccess.noKey => AppPlaceholder(
        icon: Icons.key_outlined,
        message: l10n.walkChatNoKey,
        actionLabel: l10n.walkChatOpenSettings,
        onAction: onOpenSettings,
      ),
      ChatAccess.needsConsent => const _ConsentBody(),
      ChatAccess.noModels => _NoModelsBody(onOpenSettings: onOpenSettings),
      ChatAccess.ready => _ReadyBody(onOpenSettings: onOpenSettings),
    };
  }
}

class _ConsentBody extends StatelessWidget {
  const _ConsentBody();

  @override
  Widget build(BuildContext context) {
    final (vendor, continuing) = context.select<ChatCubit, (ChatVendor, bool)>(
      (c) => (c.state.vendor, c.state.bubbles.isNotEmpty),
    );
    return ChatConsentView(
      vendor: vendor,
      continuing: continuing,
      onAccept: () => unawaited(context.read<ChatCubit>().consent()),
    );
  }
}

/// 키가 잘못됐으면 다시 받아도 같다 — 설정에서 키를 고치게 한다.
class _NoModelsBody extends StatelessWidget {
  const _NoModelsBody({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final invalidKey = context.select<ChatCubit, bool>(
      (c) => c.state.modelsInvalidKey,
    );
    return AppPlaceholder(
      icon: Icons.cloud_off_outlined,
      message: l10n.walkChatNoModelsTitle,
      actionLabel: invalidKey ? l10n.walkChatOpenSettings : l10n.commonRetry,
      onAction: invalidKey
          ? onOpenSettings
          : () => unawaited(context.read<ChatCubit>().retryModels()),
    );
  }
}

class _ReadyBody extends StatelessWidget {
  const _ReadyBody({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  /// 스낵바는 대화 영역 아래 끝 — 입력 줄 바로 위에 뜬다([AppSnackBarArea]). 탭 앱바 · 셸에서
  /// 띄운 것도 이 탭이 보이면 여기로 온다.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: AppSnackBarArea(
          child: _Conversation(onOpenSettings: onOpenSettings),
        ),
      ),
      const _TemporaryBanner(),
      const _InputArea(),
    ],
  );
}

class _TemporaryBanner extends StatelessWidget {
  const _TemporaryBanner();

  @override
  Widget build(BuildContext context) {
    final (temporary, vendor) = context.select<ChatCubit, (bool, ChatVendor)>(
      (c) => (c.state.temporary, c.state.vendor),
    );
    return temporary
        ? TemporaryChatBanner(vendor: vendor)
        : const SizedBox.shrink();
  }
}

class _InputArea extends StatelessWidget {
  const _InputArea();

  @override
  Widget build(BuildContext context) {
    assert(() {
      ChatTabDebug.inputBuilds++;
      return true;
    }());
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ChatCubit>();
    final (busy, loading, restoredDraft) = context
        .select<ChatCubit, (bool, bool, String?)>(
          (c) => (c.state.busy, c.state.loading, c.state.restoredDraft),
        );
    final (
      pending,
      block,
      preparing,
    ) = context.select<ChatCubit, (List<ChatAttachment>, AttachBlock?, bool)>(
      (c) =>
          (c.state.pendingAttachments, c.state.attachBlock, c.state.preparing),
    );
    return ChatInput(
      busy: busy,
      // 저장된 대화를 읽는 동안 보낸 질문은 cubit 이 버린다 — 꺼져 보이게 한다.
      enabled: !loading,
      // 첨부 사본을 넣는 동안 보낸 질문은 cubit 이 버린다 — 전송을 꺼 둔다.
      preparing: preparing,
      onSend: (q) {
        unawaited(cubit.send(q));
        _resyncInsets();
      },
      onStop: cubit.stop,
      restoredDraft: restoredDraft,
      onDraftRestored: cubit.consumeRestoredDraft,
      attachments: [for (final a in pending) a.ref],
      onRemoveAttachment: cubit.removePending,
      onAttach: () => unawaited(_pick(cubit)),
      canAttach: block == null,
      attachBlockedReason: block == null ? null : attachBlockText(l10n, block),
      speech: getIt.isRegistered<SpeechInput>() ? getIt<SpeechInput>() : null,
      restoreSpeech: getIt.isRegistered<SpeechRestorer>()
          ? getIt<SpeechRestorer>().restore
          : null,
    );
  }

  /// 보내며 입력칸을 비우면(조합 중인 한글이면 엔진이 IME 를 다시 시작한다) 일부 키보드가
  /// 숨었다 뜨는 애니메이션을 겹쳐 내고, 엔진에 옛 IME inset(키보드 높이)이 남을 수 있다 —
  /// 키보드가 내려가도 입력 줄 아래 빈 띠가 남았다(QA 2026-11-29). 네이티브가 지금 창의
  /// insets 를 나눠 다시 보내게 한다. 테스트 셸에는 없을 수 있다.
  static void _resyncInsets() {
    if (!getIt.isRegistered<KeyboardInsets>()) return;
    unawaited(getIt<KeyboardInsets>().resync());
  }

  /// 시스템 파일 선택기 → 고른 파일을 읽어 담는다. 선택기를 열지 못하면 조용히 넘어간다.
  static Future<void> _pick(ChatCubit cubit) async {
    final List<PickedFile> files;
    try {
      files = await getIt<ChatFilePicker>().pick();
    } on Object {
      return;
    }
    if (files.isEmpty || cubit.isClosed) return;
    await cubit.addFiles(files);
  }
}

/// 대화가 비었으면 추천 질문(아래에 이어가기 카드), 아니면 말풍선 목록.
class _Conversation extends StatelessWidget {
  const _Conversation({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final empty = context.select<ChatCubit, bool>(
      (c) => c.state.bubbles.isEmpty,
    );
    if (empty) {
      final cubit = context.read<ChatCubit>();
      final seed = context.read<_SeedBox>().notifier;
      return ValueListenableBuilder<ChatSeed?>(
        valueListenable: seed,
        builder: (context, value, _) {
          // 다른 기능이 채워 연 대화 — 그 기능의 질문 · 칩(예: 번역 결과에 대해).
          if (value != null) {
            return _SeedQuestions(
              seed: value,
              onAsk: (q) => unawaited(cubit.send(q)),
              onOffer: () async {
                final offer = value.offer;
                if (offer == null) return;
                // 한 번만 — 칩을 먼저 빼고 담는다.
                seed.value = ChatSeed(
                  files: value.files,
                  questions: value.questions,
                  onConversation: value.onConversation,
                );
                final file = await offer();
                if (file != null) await cubit.addFiles([file]);
              },
            );
          }
          // 카드는 추천 질문 아래 · 입력칸 바로 위 — 추천 질문이 가운데 주인공으로 남고, 카드는
          // 엄지 가까이에서 한 번 누르면 된다.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ChatSuggestionArea(
                  onAsk: (q) => unawaited(cubit.send(q)),
                ),
              ),
              const _ResumeSlot(),
            ],
          );
        },
      );
    }
    return _BubbleList(onOpenSettings: onOpenSettings);
  }
}

/// [ChatSeed] 알림을 아래 위젯에 건넨다 — Provider 는 Listenable 을 바로 담지 못한다.
class _SeedBox {
  const _SeedBox(this.notifier);

  final ValueNotifier<ChatSeed?> notifier;
}

/// 다른 기능이 채워 연 새 대화의 첫 화면 — 안내 한 줄 · 그 기능의 질문 칩 · 덧붙이기 칩(있으면).
class _SeedQuestions extends StatelessWidget {
  const _SeedQuestions({
    required this.seed,
    required this.onAsk,
    required this.onOffer,
  });

  final ChatSeed seed;
  final ValueChanged<String> onAsk;
  final Future<void> Function() onOffer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final offerLabel = seed.offer == null ? null : seed.offerLabel;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.attach_file,
              size: AppSpacing.xl,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.walkChatSeedPrompt,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (offerLabel != null)
                  ActionChip(
                    key: const Key('chat-seed-offer'),
                    avatar: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(offerLabel),
                    onPressed: () => unawaited(onOffer()),
                  ),
                for (final q in seed.questions)
                  ActionChip(label: Text(q), onPressed: () => onAsk(q)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 첫 화면의 이어가기 카드 자리. 임시 대화 · 대화를 읽는 동안엔 비운다. 1시간 안에 고친 가장
/// 최근 대화가 있을 때만 카드 한 장([ChatResumeCubit]).
class _ResumeSlot extends StatelessWidget {
  const _ResumeSlot();

  @override
  Widget build(BuildContext context) {
    final hidden = context.select<ChatCubit, bool>(
      (c) => c.state.temporary || c.state.loading,
    );
    if (hidden) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) =>
          ChatResumeCubit(getIt<ChatHistoryRepository>(), getIt<Clock>()),
      child: BlocBuilder<ChatResumeCubit, Conversation?>(
        builder: (context, conversation) {
          if (conversation == null) return const SizedBox.shrink();
          return ChatResumeCard(
            conversation: conversation,
            now: getIt<Clock>().now(),
            onTap: () =>
                unawaited(context.read<ChatCubit>().open(conversation.id)),
          );
        },
      ),
    );
  }
}

/// 말풍선 목록. 아래부터 쌓는다(`reverse`) — 새 말풍선 · 흘러나오는 글이 늘 아래에 보인다.
///
/// 위로 올려 둔 채(화면 높이의 ¼ 넘게) 답이 자라면 끌어내리지 않고 [ChatJumpToLatest] 를
/// 띄운다(스펙 §3.5, Q8). 맨 아래로 돌아오거나 답이 끝나면 숨긴다.
///
/// 읽던 자리 지키기: `reverse` 목록에서 마지막 말풍선이 자라면 앞 말풍선이 위로 밀린다. 위로
/// 올려 둔 동안엔 마지막 말풍선의 높이 변화([_HeightReporter])만큼 같은 레이아웃 안에서
/// 스크롤 위치를 옮겨([_KeepReadingPhysics]) 읽던 말풍선이 그 자리에 있게 한다. 답하는 중에
/// 올려 둔 뒤로 맨 아래로 돌아올 때까지 지킨다 — 끝난 뒤 진행 줄이 요약으로 접히는 것도 포함.
///
/// 말풍선 항목은 말풍선 번호로 키를 둔다 — 새 말풍선이 붙어도 펼친 요약 같은 화면 상태가
/// 제 말풍선에 남는다.
class _BubbleList extends StatefulWidget {
  const _BubbleList({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  State<_BubbleList> createState() => _BubbleListState();
}

class _BubbleListState extends State<_BubbleList> {
  final _controller = ScrollController();

  late final _growth = _Growth(onGrew: _onGrew);

  late final _physics = _KeepReadingPhysics(_growth);

  bool _showJump = false;

  /// 답하는 중에 위로 올려 둔 뒤 맨 아래로 돌아오기 전까지 — 마지막 말풍선의 높이 변화를 막는다.
  bool _keep = false;

  /// 맨 아래에서 이만큼(화면 높이 대비) 넘게 올라가 있으면 "위로 올려 둔" 것으로 본다.
  static const _awayFraction = 4;

  bool get _away =>
      _controller.hasClients &&
      _controller.offset >
          _controller.position.viewportDimension / _awayFraction;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _growth.onGrew = null;
    _controller.dispose();
    super.dispose();
  }

  /// [_Growth.armed] 를 맞춘다. 레이아웃 전에(스크롤 · 상태가 바뀔 때) 부른다.
  void _syncArm() {
    final away = _away;
    final busy = context.read<ChatCubit>().state.busy;
    if (busy && away) _keep = true;
    if (!away) _keep = false;
    _growth.armed = _keep && away;
  }

  void _onScroll() {
    _syncArm();
    if (_showJump && !_away) setState(() => _showJump = false);
  }

  void _onGrew() {
    if (!mounted) return;
    if (!_showJump && _away && context.read<ChatCubit>().state.busy) {
      setState(() => _showJump = true);
    }
  }

  void _hide() {
    if (_showJump) setState(() => _showJump = false);
  }

  void _jump() {
    _hide();
    if (!_controller.hasClients) return;
    if (AppMotion.enabled(context)) {
      unawaited(
        _controller.animateTo(
          0,
          duration: AppMotion.medium,
          curve: AppMotion.standard,
        ),
      );
    } else {
      _controller.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = context.select<ChatCubit, int>((c) => c.state.bubbles.length);
    return MultiBlocListener(
      listeners: [
        BlocListener<ChatCubit, ChatState>(
          listenWhen: (a, b) => a.busy != b.busy,
          listener: (_, _) => _syncArm(),
        ),
        // 글이 자랐다 — 마지막 말풍선이 그려지지 않을 만큼 올라가 있어도 알린다.
        // 진행 줄처럼 글 없이 자라는 것은 [_HeightReporter] 가 알린다.
        BlocListener<ChatCubit, ChatState>(
          listenWhen: (a, b) =>
              b.busy &&
              a.bubbles.lastOrNull?.text.length !=
                  b.bubbles.lastOrNull?.text.length,
          listener: (_, _) => _onGrew(),
        ),
        BlocListener<ChatCubit, ChatState>(
          listenWhen: (a, b) => a.busy && !b.busy,
          listener: (_, _) => _hide(),
        ),
      ],
      child: Stack(
        children: [
          ListView.separated(
            controller: _controller,
            physics: _physics,
            reverse: true,
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: count,
            findItemIndexCallback: (key) =>
                count - 1 - (key as ValueKey<int>).value,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) {
              final index = count - 1 - i;
              return _HeightReporter(
                key: ValueKey(index),
                growth: _growth,
                index: index,
                tracked: i == 0,
                child: _BubbleItem(
                  index: index,
                  onOpenSettings: widget.onOpenSettings,
                ),
              );
            },
          ),
          if (_showJump)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: AppSpacing.sm,
              child: Center(child: ChatJumpToLatest(onPressed: _jump)),
            ),
        ],
      ),
    );
  }
}

/// 마지막 말풍선의 높이 변화를 모아 두는 곳. [_HeightReporter] 가 레이아웃 중에 쌓고,
/// 같은 레이아웃의 [_KeepReadingPhysics] 가 꺼내 스크롤 위치에 더한다.
class _Growth {
  _Growth({this.onGrew});

  /// 쌓을까 — 위로 올려 둔 동안만([_BubbleListState._syncArm]).
  bool armed = false;

  /// 아직 스크롤 위치에 더하지 않은 높이 변화.
  double _pending = 0;

  /// 자랐을 때(프레임 뒤에 한 번).
  VoidCallback? onGrew;

  bool _scheduled = false;
  bool _grew = false;

  void report(double delta) {
    if (armed) _pending += delta;
    if (delta > 0) _grew = true;
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      // 이 프레임에 쓰이지 않은 변화는 버린다 — 나중 레이아웃에 엉뚱하게 더하지 않게.
      _pending = 0;
      final grew = _grew;
      _grew = false;
      if (grew) onGrew?.call();
    });
  }

  double take() {
    final pending = _pending;
    _pending = 0;
    return pending;
  }
}

/// 자식 높이가 바뀌면 [_Growth] 에 알린다. [tracked](마지막 말풍선)일 때만, 그리고 같은 말풍선
/// ([index])의 두 번째 레이아웃부터 — 처음 그려지거나 다른 말풍선이 되면 기준만 잡는다.
class _HeightReporter extends SingleChildRenderObjectWidget {
  const _HeightReporter({
    required this.growth,
    required this.index,
    required this.tracked,
    required super.child,
    super.key,
  });

  final _Growth growth;
  final int index;
  final bool tracked;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHeightReporter(growth, index: index, tracked: tracked);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightReporter renderObject,
  ) {
    renderObject
      ..growth = growth
      ..index = index
      ..tracked = tracked;
  }
}

class _RenderHeightReporter extends RenderProxyBox {
  _RenderHeightReporter(
    this.growth, {
    required int index,
    required bool tracked,
  }) : _index = index,
       _tracked = tracked;

  _Growth growth;

  int _index;
  set index(int value) {
    if (value == _index) return;
    _index = value;
    _last = null;
  }

  bool _tracked;
  set tracked(bool value) {
    if (value == _tracked) return;
    _tracked = value;
    _last = null;
  }

  /// 지난 레이아웃의 높이. null 이면 기준이 없다.
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    final last = _last;
    _last = height;
    if (_tracked && last != null && height != last) {
      growth.report(height - last);
    }
  }
}

/// 같은 레이아웃 안에서 [_Growth] 에 쌓인 높이 변화만큼 스크롤 위치를 옮긴다 — `reverse`
/// 목록에서 마지막 말풍선이 자라도 앞 말풍선이 화면에서 움직이지 않는다. 쌓인 게 없으면 부모 그대로.
class _KeepReadingPhysics extends ScrollPhysics {
  const _KeepReadingPhysics(this.growth, {super.parent});

  final _Growth growth;

  @override
  _KeepReadingPhysics applyTo(ScrollPhysics? ancestor) =>
      _KeepReadingPhysics(growth, parent: buildParent(ancestor));

  @override
  double adjustPositionForNewDimensions({
    required ScrollMetrics oldPosition,
    required ScrollMetrics newPosition,
    required bool isScrolling,
    required double velocity,
  }) {
    final pending = growth.take();
    if (pending != 0) {
      return (newPosition.pixels + pending).clamp(
        newPosition.minScrollExtent,
        newPosition.maxScrollExtent,
      );
    }
    return super.adjustPositionForNewDimensions(
      oldPosition: oldPosition,
      newPosition: newPosition,
      isScrolling: isScrolling,
      velocity: velocity,
    );
  }
}

/// 말풍선 하나. 자기 말풍선 · 답하는 중인지만 골라 다시 그린다 — 마지막 답의 경과 초 · 글이
/// 바뀌어도 앞의 말풍선은 그대로다.
class _BubbleItem extends StatelessWidget {
  const _BubbleItem({required this.index, required this.onOpenSettings});

  final int index;
  final VoidCallback onOpenSettings;

  void _open(BuildContext context, List<DiaryEntry> cited, DiaryEntry entry) {
    final source = ViewerSource.entries([
      for (final e in cited) e.id,
    ], AppLocalizations.of(context).walkChatCitedTitle);
    unawaited(openStoryViewer(context, source, entryId: entry.id));
  }

  /// 말풍선 길게 누르기 → 시트. [위키에 추가]는 그 턴으로 편집 화면을 연다(요청 없음),
  /// [파일로 저장]은 답을 작업 폴더에 쓴다, [지우기]는 확인 뒤에 그 턴(질문 · 답)을 지운다.
  Future<void> _actions(BuildContext context, ChatBubble bubble) async {
    final cubit = context.read<ChatCubit>();
    final role = bubble.role;
    final canAddToWiki =
        !cubit.state.temporary &&
        bubble.failure == null &&
        bubble.text.trim().isNotEmpty;
    final canSaveToFile =
        role == ChatRole.assistant &&
        bubble.failure == null &&
        bubble.text.trim().isNotEmpty;
    final action = await showBubbleActions(
      context,
      canCopy: bubble.text.trim().isNotEmpty,
      canAddToWiki: canAddToWiki,
      canSaveToFile: canSaveToFile,
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case BubbleAction.copyText:
        final l10n = AppLocalizations.of(context);
        await Clipboard.setData(ClipboardData(text: bubble.text));
        if (!context.mounted) return;
        AppSnackBar.show(
          context,
          message: l10n.walkChatCopied,
          type: AppSnackBarType.success,
        );
      case BubbleAction.saveToFile:
        final l10n = AppLocalizations.of(context);
        final tab = context.findAncestorStateOfType<_ChatTabState>();
        final path = await cubit.saveAnswer(index);
        if (!context.mounted) return;
        if (path == null) {
          AppSnackBar.show(
            context,
            message: l10n.walkChatSaveFailed,
            type: AppSnackBarType.error,
          );
          return;
        }
        AppSnackBar.show(
          context,
          message: l10n.walkChatSavedToWorkspace,
          type: AppSnackBarType.success,
          actionLabel: l10n.walkWorkspaceView,
          onAction: () => tab?._openSaved(path),
        );
      case BubbleAction.addToWiki:
        await openWikiEditor(context, _seed(cubit.state, bubble));
      case BubbleAction.deleteTurn:
        final l10n = AppLocalizations.of(context);
        final confirmed = await AppConfirmDialog.show(
          context,
          title: l10n.walkChatTurnDeleteTitle,
          content: l10n.walkChatTurnDeleteBody,
          confirmLabel: l10n.commonDelete,
        );
        if (!confirmed) return;
        await cubit.deleteTurn(role == ChatRole.user ? index : index - 1);
    }
  }

  /// 그 턴(질문 · 답 말풍선 쌍)으로 [위키에 추가] 편집 값을 만든다. 글은 누른 말풍선의 글.
  WikiEditSeed _seed(ChatState state, ChatBubble bubble) {
    final user = bubble.role == ChatRole.user;
    final question = user ? bubble : state.bubbles.elementAtOrNull(index - 1);
    final answer = user ? state.bubbles.elementAtOrNull(index + 1) : bubble;
    return WikiEditSeed.fromBubble(
      question: question?.text ?? bubble.text,
      text: bubble.text,
      conversationId: state.conversationId,
      citedEntryIds: [for (final e in answer?.cited ?? const []) e.id],
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(() {
      ChatTabDebug.bubbleBuilds.update(index, (n) => n + 1, ifAbsent: () => 1);
      return true;
    }());
    final (bubble, busy, last) = context
        .select<ChatCubit, (ChatBubble?, bool, bool)>(
          (c) => (
            c.state.bubbles.elementAtOrNull(index),
            c.state.busy,
            index == c.state.bubbles.length - 1,
          ),
        );
    if (bubble == null) return const SizedBox.shrink();
    final pending = busy && last;
    // 커서는 답을 쓰는 단계에서만 — 글 뒤에 도구를 부르는 동안엔 깜빡이지 않는다.
    final writing = switch (bubble.progress) {
      null => true,
      final p => p.current is StepWriting,
    };
    final view = ChatBubbleView(
      bubble: bubble,
      pending: pending,
      streaming: pending && bubble.text.isNotEmpty && writing,
      onOpenCited: (cited, entry) => _open(context, cited, entry),
      onOpenSettings: onOpenSettings,
      attachmentExists: getIt<Workspace>().exists,
      readImage: getIt<Workspace>().readBytes,
      onOpenAttachment: (path) => unawaited(openWorkspaceFile(context, path)),
      onOpenForm: (form) => unawaited(
        openChatFormFill(
          context,
          form,
          onSaved: context.read<ChatCubit>().markFormSaved,
        ),
      ),
      onUndoAction: (callId) =>
          unawaited(context.read<ChatCubit>().undoAction(callId)),
      onConfirmAction: context.read<ChatCubit>().confirmAction,
      // 답하는 중엔 턴을 지우지 않는다.
      onLongPress: busy ? null : () => unawaited(_actions(context, bubble)),
    );
    final seq = bubble.seq;
    // 평가는 저장된 턴의 다 끝난 답에만(설계 2026-12-19 §3.1).
    if (bubble.role != ChatRole.assistant ||
        seq == null ||
        pending ||
        bubble.failure != null ||
        bubble.text.trim().isEmpty) {
      return view;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        view,
        _BubbleFeedback(index: index, seq: seq),
      ],
    );
  }
}

/// 답 말풍선 아래 👍 👎. 그 턴의 평가만 골라 본다 — 다른 평가가 바뀌어도 다시 그리지 않는다.
class _BubbleFeedback extends StatelessWidget {
  const _BubbleFeedback({required this.index, required this.seq});

  final int index;
  final int seq;

  Future<void> _rate(BuildContext context, AnswerRating rating) async {
    final cubit = context.read<ChatCubit>();
    final askReasons = await cubit.rate(index, rating);
    if (!askReasons || !context.mounted) return;
    final picked = await showDislikeReasonSheet(context);
    if (picked == null) return;
    await cubit.setDislikeReasons(index, picked.reasons, picked.note);
  }

  @override
  Widget build(BuildContext context) {
    final (temporary, rating) = context
        .select<ChatCubit, (bool, AnswerRating?)>(
          (c) => (c.state.temporary, c.state.feedback[seq]?.rating),
        );
    if (temporary) return const SizedBox.shrink();
    return AnswerFeedbackBar(
      rating: rating,
      onRate: (r) => unawaited(_rate(context, r)),
    );
  }
}
