import 'dart:convert';

import 'package:intl/intl.dart';

/// 하루 되짚기 · 돌아보기 프롬프트가 함께 쓰는 글 도우미. 순수 함수.
abstract final class LifePrompt {
  /// 앱 언어 코드 → 지시에 쓸 이름. 모르는 코드는 그대로 보인다.
  static String languageName(String? locale) =>
      switch (locale?.split(RegExp('[_-]')).first) {
        null || 'ko' => '한국어',
        'en' => '영어(English)',
        'ja' => '일본어(日本語)',
        final code => "언어 코드 '$code' 의 언어",
      };

  static final _time = DateFormat('HH:mm');
  static final _day = DateFormat('yyyy-MM-dd');
  static final _count = NumberFormat.decimalPattern('en');

  static String time(DateTime t) => _time.format(t);
  static String day(DateTime d) => _day.format(d);
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// `2026-12-19 (Sat)` — 기기 언어와 상관없이 같은 모양.
  static String dayWithWeekday(DateTime d) =>
      '${_day.format(d)} (${_weekdays[d.weekday - 1]})';
  static String count(int n) => _count.format(n);

  /// 글을 [max] 글자(UTF-16 단위가 아니라 rune)로 자른다. 줄바꿈은 공백으로.
  static String clip(String text, int max) {
    final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final runes = flat.runes.toList();
    if (runes.length <= max) return flat;
    return '${String.fromCharCodes(runes.take(max))}…';
  }

  /// 답 글에서 첫 JSON 객체를 꺼낸다. 코드 블록(```json)이나 앞뒤 설명이 붙어도 된다. 없으면 null.
  static Map<String, Object?>? jsonObject(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end <= start) return null;
    try {
      final decoded = jsonDecode(text.substring(start, end + 1));
      return decoded is Map<String, Object?> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
