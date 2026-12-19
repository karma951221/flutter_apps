import 'translation.dart';

/// 번역 기록 검색(설계 §4) — 가게 이름 · 원문 · 번역 · 읽는 법 · 설명 중 하나에 [query] 가 들어 있나.
/// 대소문자 · 앞뒤 공백은 보지 않는다. 빈 검색어는 아무것도 맞지 않는다.
bool matchesTranslation(Translation t, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return false;
  bool has(String s) => s.toLowerCase().contains(q);
  if (has(t.title)) return true;
  for (final line in t.lines) {
    final hit = switch (line) {
      TranslationItem(:final orig, :final tr, :final reading, :final desc) =>
        has(orig) || has(tr) || has(reading) || has(desc),
      TranslationText(:final orig, :final tr) ||
      TranslationSection(:final orig, :final tr) => has(orig) || has(tr),
    };
    if (hit) return true;
  }
  return false;
}
