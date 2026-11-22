import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/chat/entity/chat_message.dart';
import '../../../domain/safety/entity/report_target.dart';
import '../../common/date_label.dart';
import '../../common/failure_message.dart';
import '../../common/labels.dart';
import '../../common/widget/refresh_on_signal.dart';
import '../../safety/widget/block_confirm.dart';
import '../../safety/widget/report_sheet.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import '../widget/chat_composer.dart';
import '../widget/chat_message_row.dart';

/// 모닥 채팅(/groups/:id/chat) — 아래부터 쌓는 목록, 위로 올리면 이전 대화, 실시간 새 메시지.
/// 내 메시지를 길게 누르면 지우기, 남의 메시지는 신고 · 차단. 꺼진 모닥은 입력창 대신 안내 띠.
class ChatPage extends StatelessWidget {
  const ChatPage({
    required this.groupId,
    required this.onOpenUser,
    this.title,
    this.refreshOn,
    super.key,
  });

  final String groupId;

  /// 사람 프로필로.
  final ValueChanged<String> onOpenUser;

  /// 모닥 이름을 읽기 전 상단 바 제목. 없으면 "채팅". 읽고 나면 모닥 이름을 보인다.
  final String? title;

  /// 이 화면이 다시 보일 때 울린다(사람 프로필에서 차단하고 돌아옴 등). 목록을 서버와 다시 맞춘다.
  final Listenable? refreshOn;

  static const closedMessage = '꺼진 모닥이에요. 지난 이야기만 볼 수 있어요.';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ChatCubit>(param1: groupId)..start(),
    child: RefreshOnSignal(
      signal: refreshOn,
      onSignal: (context) {
        final cubit = context.read<ChatCubit>();
        if (cubit.state.status == ChatStatus.loaded) cubit.refresh();
      },
      child: _ChatView(title: title ?? '채팅', onOpenUser: onOpenUser),
    ),
  );
}

enum _OtherAction { report, block }

class _ChatView extends StatefulWidget {
  const _ChatView({required this.title, required this.onOpenUser});

  final String title;
  final ValueChanged<String> onOpenUser;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // 앱으로 돌아오면 그사이 지워진 메시지 · 놓친 메시지를 맞추고 읽음을 남긴다.
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<ChatCubit>().refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<bool> _send(String body) async {
    final failure = await context.read<ChatCubit>().send(body);
    if (!mounted) return false;
    if (failure != null) {
      showFailureSnackBar(context, failure);
      return false;
    }
    return true;
  }

  Future<void> _onLongPress(ChatMessage message) async {
    if (message.isMine) return _confirmDelete(message);
    final senderId = message.senderId;
    final action = await showAppSheet<_OtherAction>(
      context: context,
      builder: (sheetContext) => AppSheetScaffold(
        title: message.senderNickname ?? ModakLabels.unknownNickname,
        children: [
          AppListTile(
            key: const Key('message-report'),
            leading: const Icon(Icons.flag_outlined),
            title: const Text('신고하기'),
            onTap: () => Navigator.of(sheetContext).pop(_OtherAction.report),
          ),
          if (senderId != null)
            AppListTile(
              key: const Key('message-block'),
              leading: const Icon(Icons.block_outlined),
              title: const Text(blockLabel),
              onTap: () => Navigator.of(sheetContext).pop(_OtherAction.block),
            ),
        ],
      ),
    );
    if (!mounted) return;
    switch (action) {
      case _OtherAction.report:
        await showReportSheet(context, ReportTarget.message(message.id));
      case _OtherAction.block when senderId != null:
        await _confirmBlock(senderId, message.senderNickname);
      case _OtherAction.block || null:
        break;
    }
  }

  Future<void> _confirmDelete(ChatMessage message) async {
    final cubit = context.read<ChatCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: '메시지를 지울까요?',
      content: '지운 메시지는 되돌릴 수 없어요.',
      confirmLabel: '지우기',
    );
    if (!confirmed || !mounted) return;
    final failure = await cubit.delete(message.id);
    if (!mounted) return;
    if (failure != null) showFailureSnackBar(context, failure);
  }

  Future<void> _confirmBlock(String userId, String? nickname) async {
    final cubit = context.read<ChatCubit>();
    final confirmed = await confirmBlock(context, nickname);
    if (!confirmed || !mounted) return;
    final failure = await cubit.block(userId);
    if (!mounted) return;
    showActionResult(context, failure, success: blockedMessage);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: BlocSelector<ChatCubit, ChatState, String?>(
        selector: (state) => state.groupName,
        builder: (context, name) => Text(
          name ?? widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ),
    body: BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) => switch (state.status) {
        ChatStatus.loading => const AppLoading(delayed: true),
        ChatStatus.failed => Center(
          child: AppPlaceholder(
            icon: Icons.cloud_off_outlined,
            message: failureMessage(
              context,
              state.failure ?? const Failure.unknown(),
            ),
            actionLabel: '다시 시도',
            onAction: context.read<ChatCubit>().retry,
          ),
        ),
        ChatStatus.loaded => Column(
          children: [
            Expanded(child: _messages(context, state)),
            if (state.isGroupClosed)
              const SafeArea(
                top: false,
                child: AppBanner(
                  key: Key('chat-closed-banner'),
                  icon: Icons.local_fire_department_outlined,
                  message: ChatPage.closedMessage,
                ),
              )
            else
              ChatComposer(isSending: state.isSending, onSend: _send),
          ],
        ),
      },
    ),
  );

  Widget _messages(BuildContext context, ChatState state) {
    final cubit = context.read<ChatCubit>();
    final messages = state.messages;
    if (messages.isEmpty) {
      return RefreshIndicator(
        onRefresh: cubit.refresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: const AppPlaceholder(
                icon: Icons.forum_outlined,
                message: '아직 나눈 이야기가 없어요',
                description: '먼저 인사를 건네 보세요',
              ),
            ),
          ),
        ),
      );
    }
    final showFooter = state.canLoadMore || state.isLoadingMore;
    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: AppLoadMoreListener(
        onLoadMore: cubit.loadMore,
        child: ListView.builder(
          key: const Key('chat-list'),
          reverse: true,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          itemCount: messages.length + (showFooter ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == messages.length) {
              return AppListFooter(
                isLoadingMore: state.isLoadingMore,
                canLoadMore: state.canLoadMore,
              );
            }
            final message = messages[index];
            // reverse 목록이라 index + 1 이 바로 위(더 이전) 메시지다.
            final older = index + 1 < messages.length
                ? messages[index + 1]
                : null;
            final newDay =
                older == null ||
                !DateLabel.isSameDay(older.createdAt, message.createdAt);
            final showSender =
                newDay ||
                older.kind == MessageKind.system ||
                older.senderId != message.senderId;
            final senderId = message.senderId;
            final row = ChatMessageRow(
              key: Key('message-${message.id}'),
              message: message,
              showSender: showSender,
              onLongPress: message.kind == MessageKind.text
                  ? () => _onLongPress(message)
                  : null,
              onOpenSender: senderId == null
                  ? null
                  : () => widget.onOpenUser(senderId),
            );
            if (!newDay) return row;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [ChatDaySeparator(message.createdAt), row],
            );
          },
        ),
      ),
    );
  }
}
