import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ai_fill/ai_fill_chip.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import 'todo_form_chip.dart';

/// 방금 끝난 답이 채운 "AI로 채우기" 초안([ChatState.formRequest])이 생기면 그 작성 화면을, 할 일
/// ([ChatState.todoFormRequest])이면 확인 시트를 한 번 연다. 할 일은 공통 구조로 옮기기 전까지 따로 다룬다.
///
/// 물어보기 잠금 게이트 안쪽에 둔다 — 잠긴 동안은 트리에 없어 요청이 남고, 풀려 다시 생길 때 연다.
/// 탭이 가려져 있으면([active] false) 보이게 될 때 연다. 쓰기 승인 시트([ChatState.pendingApproval])와
/// 같은 규칙이다. 연 뒤에는 칩으로 다시 연다.
class ChatFormHost extends StatefulWidget {
  const ChatFormHost({required this.active, required this.child, super.key});

  final bool active;
  final Widget child;

  @override
  State<ChatFormHost> createState() => _ChatFormHostState();
}

class _ChatFormHostState extends State<ChatFormHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(ChatFormHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }
  }

  void _sync() {
    if (!mounted || !widget.active) return;
    final cubit = context.read<ChatCubit>();
    if (cubit.state.todoFormRequest case final todo?) {
      cubit.consumeTodoFormRequest();
      unawaited(
        openChatTodoForm(context, todo, onSaved: cubit.markTodoFormSaved),
      );
    }
    final form = cubit.state.formRequest;
    if (form == null) return;
    // 먼저 비운다 — 한 번만 연다. 칩으로 연 작성 화면이 이미 떠 있으면 openChatFormFill 이
    // 열지 않는다(요청만 비워 겹쳐 열려 두 번 저장하지 않게).
    cubit.consumeFormRequest();
    unawaited(openChatFormFill(context, form, onSaved: cubit.markFormSaved));
  }

  @override
  Widget build(BuildContext context) => BlocListener<ChatCubit, ChatState>(
    listenWhen: (a, b) =>
        (b.formRequest != null && a.formRequest != b.formRequest) ||
        (b.todoFormRequest != null && a.todoFormRequest != b.todoFormRequest),
    listener: (_, _) => _sync(),
    child: widget.child,
  );
}
