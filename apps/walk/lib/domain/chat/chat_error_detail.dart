import 'dart:developer' as developer;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_error_detail.freezed.dart';

/// 실패가 난 단계. HTTP 가 아니면 [ChatErrorDetail.httpStatus] 는 null.
enum ChatErrorStage {
  /// 2xx 가 아닌 응답.
  http,

  /// 스트림 안의 오류 이벤트, 또는 완료 이벤트 없이 끝난 스트림.
  stream,

  /// 이벤트 · 본문 모양이 예상과 다르다(JSON · 캐스트).
  parse,

  /// 연결 · 시간 초과.
  network,

  /// 완료됐지만 쓸 글이 없다.
  empty,

  /// 앱 안의 예외.
  internal,
}

/// 실패 하나의 짧은 진단 — 화면의 진단 줄과 `chat.error` 로그에 같은 글을 쓴다.
///
/// [message] 는 벤더 `error.message`(또는 예외 설명)를 [chatErrorMessageLimit] 자로 자르고
/// API 키처럼 보이는 것(`sk-…`)을 가린 것. 만들 때는 [chatErrorDetailOf] 를 쓴다.
@freezed
class ChatErrorDetail with _$ChatErrorDetail {
  @override
  final ChatErrorStage stage;

  /// [ChatErrorStage.http] 의 상태 코드.
  @override
  final int? httpStatus;

  /// 벤더 `error.type`.
  @override
  final String? type;

  /// 벤더 `error.code`.
  @override
  final String? code;

  @override
  final String? message;

  const ChatErrorDetail({
    required this.stage,
    this.httpStatus,
    this.type,
    this.code,
    this.message,
  });

  /// 한 줄 요약 — `HTTP 400 · invalid_request_error · You have reached …`.
  String get summary => [
    switch ((stage, httpStatus)) {
      (ChatErrorStage.http, final int status) => 'HTTP $status',
      _ => stage.name,
    },
    ?type,
    if (code != type) ?code,
    ?message,
  ].join(' · ');

  /// 사용 한도 안내([isUsageLimitMessage])에 적힌 다시 쓸 수 있는 때(UTC). 없으면 null.
  DateTime? get resumesAt => usageLimitResumesAt(message);
}

/// 화면 · 로그에 남기는 메시지 최대 길이.
const chatErrorMessageLimit = 300;

final RegExp _keyLike = RegExp(r'sk-[A-Za-z0-9_\-]{6,}');

/// 키처럼 보이는 것을 가리고 앞뒤 공백 · 줄바꿈을 접은 뒤 [chatErrorMessageLimit] 자로 자른다.
/// 비면 null.
String? sanitizeChatErrorMessage(String? raw) {
  if (raw == null) return null;
  final text = raw
      .replaceAll(_keyLike, 'sk-•••')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (text.isEmpty) return null;
  if (text.length <= chatErrorMessageLimit) return text;
  return '${text.substring(0, chatErrorMessageLimit)}…';
}

/// [message] 를 [sanitizeChatErrorMessage] 로 다듬어 만든다.
ChatErrorDetail chatErrorDetailOf(
  ChatErrorStage stage, {
  int? httpStatus,
  String? type,
  String? code,
  String? message,
}) => ChatErrorDetail(
  stage: stage,
  httpStatus: httpStatus,
  type: type,
  code: code,
  message: sanitizeChatErrorMessage(message),
);

/// Anthropic 이 조직의 월 사용 한도(콘솔 Limits)에 닿았을 때 400 `invalid_request_error` 로
/// 보내는 메시지인가 — "You have reached your specified API usage limits. You will regain
/// access on 2026-12-01 at 00:00 UTC." 대소문자는 가리지 않는다.
bool isUsageLimitMessage(String? message) =>
    message != null && message.toLowerCase().contains('usage limit');

final RegExp _regainAccess = RegExp(
  r'regain access on (\d{4})-(\d{2})-(\d{2})(?:\s+at\s+(\d{1,2}):(\d{2}))?',
  caseSensitive: false,
);

/// 사용 한도 메시지의 "regain access on YYYY-MM-DD [at HH:MM UTC]" → UTC 시각. 없으면 null.
DateTime? usageLimitResumesAt(String? message) {
  if (!isUsageLimitMessage(message)) return null;
  final match = _regainAccess.firstMatch(message!);
  if (match == null) return null;
  int part(int i) => int.parse(match.group(i) ?? '0');
  final at = DateTime.utc(part(1), part(2), part(3), part(4), part(5));
  // 잘못된 날짜(13월 등)는 DateTime 이 넘겨 버린다 — 그대로 맞는지 확인한다.
  return at.month == part(2) && at.day == part(3) ? at : null;
}

/// 디버그 · 프로필 빌드에서만 `chat.error` 로 남긴다. [where] 는 부른 곳(chat · draft · wiki).
void logChatError(String where, ChatErrorDetail? detail, {Object? failure}) {
  if (const bool.fromEnvironment('dart.vm.product')) return;
  developer.log(
    '$where${failure == null ? '' : ' $failure'}: '
    '${detail?.summary ?? '(no detail)'}',
    name: 'chat.error',
  );
}
