import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';

/// 메시지 종류 — 사람이 쓴 글(text) · 들어옴 · 나감 · 불 지피기 같은 알림(system).
enum MessageKind {
  text('text'),
  system('system');

  const MessageKind(this.wire);

  final String wire;

  /// 모르는 값은 system 으로 본다 — 보낸 이 없이 가운데 안내로 그리는 쪽이 안전하다.
  static MessageKind fromWire(String? value) =>
      value == text.wire ? text : system;
}

/// 모닥 채팅 메시지 — `modak_messages_visible` 의 한 행(chat plan "도메인").
@freezed
class ChatMessage with _$ChatMessage {
  @override
  final String id;
  @override
  final String groupId;

  /// 시스템 메시지 · 탈퇴한 사람이면 null.
  @override
  final String? senderId;
  @override
  final MessageKind kind;
  @override
  final String body;
  @override
  final DateTime createdAt;
  @override
  final String? senderNickname;
  @override
  final String? senderAvatarUrl;

  /// 내가 보낸 메시지인지 — 저장소가 지금 로그인한 사용자와 비교해 채운다.
  @override
  final bool isMine;

  const ChatMessage({
    required this.id,
    required this.groupId,
    this.senderId,
    required this.kind,
    required this.body,
    required this.createdAt,
    this.senderNickname,
    this.senderAvatarUrl,
    this.isMine = false,
  });
}
