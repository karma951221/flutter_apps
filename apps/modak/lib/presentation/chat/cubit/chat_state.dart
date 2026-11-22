import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/chat/entity/chat_message.dart';

part 'chat_state.freezed.dart';

enum ChatStatus {
  /// 첫 대화를 읽는 중.
  loading,

  /// 첫 읽기 실패 — 다시 시도.
  failed,

  /// 대화를 보여 준다.
  loaded,
}

/// 모닥 채팅 화면 상태(design.md §3 채팅).
@freezed
class ChatState with _$ChatState {
  @override
  final ChatStatus status;

  /// 최신이 앞(index 0)이다 — `reverse` 목록이 아래부터 쌓는다.
  @override
  final List<ChatMessage> messages;

  /// 더 이전 대화의 커서. null 이면 끝까지 읽었다.
  @override
  final String? nextCursor;

  @override
  final bool isLoadingMore;

  /// 보내는 중.
  @override
  final bool isSending;

  /// 꺼진 모닥 — 입력창 대신 안내 띠.
  @override
  final bool isGroupClosed;

  /// 모닥 이름 — 상단 바 제목. 읽기 전이거나 읽지 못하면 null.
  @override
  final String? groupName;

  /// 이 화면에서 차단한 사람 — 실시간으로 오는 메시지도 숨긴다.
  @override
  final Set<String> hiddenSenderIds;

  /// 첫 읽기 실패.
  @override
  final Failure? failure;

  const ChatState({
    this.status = ChatStatus.loading,
    this.messages = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.isSending = false,
    this.isGroupClosed = false,
    this.groupName,
    this.hiddenSenderIds = const {},
    this.failure,
  });

  bool get canLoadMore => nextCursor != null;
}
