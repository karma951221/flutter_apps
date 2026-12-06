import 'dart:convert';

import '../entity/todo_item.dart';
import '../entity/wall_clock.dart';
import '../usecase/todo_use_case.dart';

/// 할 일 AI 정리 요청의 system · user 글과 답 파싱(스펙 2026-12-06 §5). 순수 함수.
///
/// 답은 JSON 한 개: `{"items": [{"title": "…", "due": "YYYY-MM-DD" | null, "note": "…" | null}]}`.
abstract final class TodoParsePrompt {
  /// 보내는 글의 최대 길이(글자).
  static const maxInputLength = 1000;

  static String system(String? locale) => [
    '너는 할 일 앱에서 사용자가 짧게 적은 글을 할 일 항목들로 나눈다.',
    '규칙:',
    '1. 해야 할 일 하나하나를 항목 하나로. "장보기 우유 계란"처럼 한 일의 세부는 항목을 나누거나 메모로 둔다 — '
        '사람이 체크하기 좋은 단위로.',
    '2. 제목은 짧은 동사구(예: "보고서 쓰기", "우유 사기"), $kTodoTitleMax자 이하.',
    '3. 마감(…까지, 내일, 금요일)이 있으면 아래 오늘 날짜 기준 YYYY-MM-DD 로, 없으면 null. 지어내지 않는다.',
    '4. 덧붙일 세부가 있을 때만 note, 아니면 null.',
    '5. 항목은 최대 $kTodoDraftMax개.',
    '언어: 제목 · 메모는 사용자가 쓴 언어 그대로(${_languageName(locale)} 화면).',
    '답은 JSON 객체 하나만 돌려준다. 설명 · 코드 블록 없이.',
    '{"items": [{"title": "<제목>", "due": "<YYYY-MM-DD 또는 null>", "note": "<메모 또는 null>"}]}',
  ].join('\n');

  /// [now] 의 날짜 · 요일을 기준으로 싣는다.
  static String user(String text, DateTime now) {
    final trimmed = text.trim();
    final input = trimmed.length > maxInputLength
        ? trimmed.substring(0, maxInputLength)
        : trimmed;
    return [
      '오늘: ${formatWallDate(now)} (${_weekdays[now.weekday - 1]})',
      '글:',
      input,
    ].join('\n');
  }

  static const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

  /// 답에서 항목을 꺼낸다. 앞뒤 설명 · 코드 울타리는 무시하고 첫 `{` 부터 끝 `}` 까지 읽는다.
  /// 빈 제목은 버리고, 날짜가 틀리면 마감 없음, [kTodoDraftMax] 개까지. 읽을 수 없으면 빈 목록.
  static List<TodoDraft> parse(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end <= start) return const [];
    final Object? json;
    try {
      json = jsonDecode(text.substring(start, end + 1));
    } on FormatException {
      return const [];
    }
    if (json is! Map<String, Object?>) return const [];
    final items = json['items'];
    if (items is! List) return const [];
    final result = <TodoDraft>[];
    for (final item in items) {
      if (result.length >= kTodoDraftMax) break;
      if (item is! Map<String, Object?>) continue;
      final title = switch (item['title']) {
        final String t => clipTodoText(_flat(t), kTodoTitleMax),
        _ => '',
      };
      if (title.isEmpty) continue;
      result.add(
        TodoDraft(
          title: title,
          note: switch (item['note']) {
            final String n => clipTodoText(n.trim(), kTodoNoteMax),
            _ => '',
          },
          due: parseDueDate(item['due']),
        ),
      );
    }
    return result;
  }

  /// `YYYY-MM-DD` 만 받는다. 틀리면 null.
  static DateTime? parseDueDate(Object? v) {
    if (v is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v.trim())) {
      return null;
    }
    try {
      return dayOf(parseWallClock(v.trim()));
    } on FormatException {
      return null;
    }
  }

  static String _flat(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

  static String _languageName(String? locale) =>
      switch (locale?.split(RegExp('[_-]')).first) {
        null || 'ko' => '한국어',
        'en' => '영어(English)',
        'ja' => '일본어(日本語)',
        final code => "언어 코드 '$code' 의 언어",
      };
}
