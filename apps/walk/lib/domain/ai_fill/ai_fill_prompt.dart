import '../schedule/entity/wall_clock.dart';
import 'ai_fill_form.dart';

/// 작성 화면 안 "AI로 채우기" 한 번 호출의 system · user 글. 순수 함수.
///
/// 보내는 것은 **적은 글 · 오늘 날짜(요일) · 시간대 · 폼 도구 스펙**뿐이다 — 사용자 기록 · 지금 폼 내용은
/// 보내지 않는다.
abstract final class AiFillPrompt {
  /// 보내는 글의 최대 길이(글자).
  static const maxInputLength = 500;

  static String system(AiFillForm form) => [
    '너는 앱의 작성 화면을 채우는 도우미다. 사용자가 짧게 적은 글을 읽고 ${form.name} 도구를 정확히 한 번 '
        '부른다. 글로 답하지 않는다.',
    '날짜는 아래 오늘 날짜 기준으로 바꾸고, 말하지 않은 값은 지어내지 않고 뺀다.',
    '값은 사용자가 쓴 언어 그대로.',
    form.chatRule,
  ].join('\n');

  /// [now] 의 날짜 · 요일 · 시간대를 기준으로 싣는다.
  static String user(String text, DateTime now) {
    final trimmed = text.trim();
    final input = trimmed.length > maxInputLength
        ? trimmed.substring(0, maxInputLength)
        : trimmed;
    return [
      '오늘: ${formatWallDate(now)} (${_weekdays[now.weekday - 1]}), 시간대 ${now.timeZoneName}',
      '글:',
      input,
    ].join('\n');
  }

  static const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];
}
