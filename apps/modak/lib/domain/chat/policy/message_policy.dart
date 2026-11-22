import 'package:core/core.dart';

/// 메시지 입력 규칙 — 앞뒤 공백을 지운 뒤 1~1000자(chat 결정 2, 서버 check 와 같은 값).
/// 길이는 Postgres `char_length` 와 같은 코드 포인트 수로 센다.
abstract final class MessagePolicy {
  static const maxLength = 1000;

  /// 다듬은 본문, 또는 [FailureCode.messageContentRequired] · [FailureCode.messageTooLong].
  static Result<String> normalize(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      return const Err(
        Failure.validation(
          message: '보낼 내용을 입력하세요',
          field: 'body',
          failureCode: FailureCode.messageContentRequired,
        ),
      );
    }
    if (trimmed.runes.length > maxLength) {
      return const Err(
        Failure.validation(
          message: '메시지는 $maxLength자 이하여야 합니다',
          field: 'body',
          failureCode: FailureCode.messageTooLong,
        ),
      );
    }
    return Ok(trimmed);
  }
}
