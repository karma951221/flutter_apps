import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/chat/entity/chat_message.dart';
import '../../../domain/chat/usecase/chat_use_case.dart';
import '../../../domain/group/usecase/group_use_case.dart';
import '../../../domain/safety/usecase/safety_use_case.dart';
import 'chat_state.dart';

/// 모닥 채팅 — 최신 30개를 읽고, 실시간 새 메시지를 붙이고(id 로 겹침 제거), 위로 올리면
/// 이전 대화를 커서로 더 읽는다(chat 결정 4 · 5).
///
/// 지운 메시지는 실시간으로 오지 않는다(chat plan "2단계 숙제") — 다시 들어올 때 ·
/// 당겨서 새로고침 · 앱으로 돌아올 때 [refresh] 가 목록을 서버와 다시 맞춘다.
@injectable
class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._chat, this._groups, this._safety, @factoryParam this.groupId)
    : super(const ChatState());

  final ChatUseCase _chat;
  final GroupUseCase _groups;
  final SafetyUseCase _safety;
  final String groupId;

  StreamSubscription<ChatMessage>? _subscription;

  /// 화면을 열 때 한 번 — 모닥 상태 · 첫 페이지를 읽고 실시간을 듣는다.
  Future<void> start() async {
    _subscription ??= _chat
        .watch(groupId)
        // 실시간이 끊겨도 화면은 그대로 둔다 — 새로고침이 다시 맞춘다.
        .listen(_onLive, onError: (Object _) {});
    unawaited(_loadGroup());
    await _loadFirst();
  }

  Future<void> retry() => _loadFirst();

  /// 첫 페이지를 다시 읽어 목록을 서버와 맞춘다. 읽는 사이 실시간으로 온 더 새 메시지는 남긴다.
  Future<void> refresh() async {
    if (state.status != ChatStatus.loaded) return _loadFirst();
    final before = {for (final m in state.messages) m.id};
    final result = await _chat.history(groupId);
    if (isClosed) return;
    if (result case Ok(value: final page)) {
      final arrived = [
        for (final m in state.messages)
          if (!before.contains(m.id)) m,
      ];
      emit(
        state.copyWith(
          messages: _merge(page.items, arrived),
          nextCursor: page.nextCursor,
        ),
      );
      unawaited(markRead());
    }
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (state.status != ChatStatus.loaded ||
        state.isLoadingMore ||
        cursor == null) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    final result = await _chat.history(groupId, cursor: cursor);
    if (isClosed) return;
    emit(switch (result) {
      Ok(value: final page) => state.copyWith(
        messages: _merge(state.messages, page.items),
        nextCursor: page.nextCursor,
        isLoadingMore: false,
      ),
      // 더 읽기 실패는 조용히 멈춘다 — 다시 올리면 다시 묻는다.
      Err() => state.copyWith(isLoadingMore: false),
    });
  }

  /// 보내기. 성공하면 null, 실패하면 그 실패(화면이 입력을 지우지 않고 스낵바로 알린다).
  Future<Failure?> send(String body) async {
    if (state.isSending || state.isGroupClosed) return null;
    emit(state.copyWith(isSending: true));
    final result = await _chat.send(groupId, body);
    if (isClosed) return null;
    switch (result) {
      case Ok(value: final message):
        emit(
          state.copyWith(
            messages: _merge(state.messages, [message]),
            isSending: false,
          ),
        );
        return null;
      case Err(:final failure):
        emit(
          state.copyWith(
            isSending: false,
            isGroupClosed:
                state.isGroupClosed ||
                failure.failureCode == FailureCode.groupClosed,
          ),
        );
        return failure;
    }
  }

  /// 내 메시지 지우기.
  Future<Failure?> delete(String messageId) async {
    final result = await _chat.delete(messageId);
    if (isClosed) return null;
    switch (result) {
      case Ok():
        emit(
          state.copyWith(
            messages: [
              for (final m in state.messages)
                if (m.id != messageId) m,
            ],
          ),
        );
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  /// 보낸 사람 차단 — 성공하면 그 사람의 메시지를 이 화면에서 바로 숨긴다.
  Future<Failure?> block(String userId) async {
    final result = await _safety.block(userId);
    if (isClosed) return null;
    switch (result) {
      case Ok():
        final hidden = {...state.hiddenSenderIds, userId};
        emit(
          state.copyWith(
            hiddenSenderIds: hidden,
            messages: [
              for (final m in state.messages)
                if (m.senderId != userId) m,
            ],
          ),
        );
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  /// 내 멤버 행의 읽은 시각을 지금으로. 실패해도 화면에는 알리지 않는다.
  Future<void> markRead() async {
    if (state.isGroupClosed) return;
    await _chat.markRead(groupId);
  }

  Future<void> _loadFirst() async {
    emit(state.copyWith(status: ChatStatus.loading, failure: null));
    final result = await _chat.history(groupId);
    if (isClosed) return;
    switch (result) {
      case Ok(value: final page):
        emit(
          state.copyWith(
            status: ChatStatus.loaded,
            // 읽는 사이 실시간으로 먼저 온 메시지도 합친다.
            messages: _merge(page.items, state.messages),
            nextCursor: page.nextCursor,
          ),
        );
        unawaited(markRead());
      case Err(:final failure):
        emit(state.copyWith(status: ChatStatus.failed, failure: failure));
    }
  }

  /// 모닥이 꺼졌는지만 본다. 못 읽으면 열린 것으로 두고, 보내기 거부(`group_closed`)가 바로잡는다.
  Future<void> _loadGroup() async {
    final result = await _groups.fetch(groupId);
    if (isClosed) return;
    if (result case Ok(value: final group)) {
      emit(
        state.copyWith(
          groupName: group.name,
          isGroupClosed: state.isGroupClosed || group.isClosed,
        ),
      );
    }
  }

  void _onLive(ChatMessage message) {
    if (isClosed) return;
    if (state.messages.any((m) => m.id == message.id)) return;
    final merged = _merge(state.messages, [message]);
    if (merged.length == state.messages.length) return;
    emit(state.copyWith(messages: merged));
    if (!message.isMine && state.status == ChatStatus.loaded) {
      unawaited(markRead());
    }
  }

  /// 합치고 id 로 겹침을 지운 뒤 최신이 앞이 되게 정렬한다. 숨긴 사람의 메시지는 뺀다.
  List<ChatMessage> _merge(List<ChatMessage> a, List<ChatMessage> b) {
    final byId = <String, ChatMessage>{};
    for (final m in [...a, ...b]) {
      if (m.senderId != null && state.hiddenSenderIds.contains(m.senderId)) {
        continue;
      }
      byId.putIfAbsent(m.id, () => m);
    }
    return byId.values.toList()..sort((x, y) {
      final byTime = y.createdAt.compareTo(x.createdAt);
      return byTime != 0 ? byTime : y.id.compareTo(x.id);
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
