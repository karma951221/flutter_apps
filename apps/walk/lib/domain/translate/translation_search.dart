import 'translate_language.dart';
import 'translation.dart';

/// 번역 기록 검색(설계 §4) — 가게 이름 · 원문 · 번역 · 읽는 법 · 설명 중 [query] 가 든 첫 곳을 보일 글로
/// 준다. 없으면 null. 대소문자 · 앞뒤 공백은 보지 않는다. 빈 검색어는 아무것도 맞지 않는다.
String? findInTranslation(Translation t, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return null;
  bool has(String s) => s.toLowerCase().contains(q);
  String shown(String orig, String tr, [String? desc]) => [
    for (final part in [orig, tr, ?desc])
      if (part.isNotEmpty) part,
  ].join(' · ');
  if (has(t.title)) return t.title;
  for (final line in t.lines) {
    final hit = switch (line) {
      TranslationItem(:final orig, :final tr, :final reading, :final desc) =>
        has(orig) || has(tr) || has(reading)
            ? shown(orig, tr)
            // 설명에서만 맞았으면 왜 나왔는지 보이게 설명까지.
            : has(desc)
            ? shown(orig, tr, desc)
            : null,
      TranslationText(:final orig, :final tr) ||
      TranslationSection(
        :final orig,
        :final tr,
      ) => has(orig) || has(tr) ? shown(orig, tr) : null,
    };
    if (hit != null) return hit;
  }
  return null;
}

/// 원문 → 대상 언어 조합. 코드는 [TranslateLanguage.normalize] 를 거친 것.
typedef LanguagePair = ({String source, String target});

/// 원문 언어를 모르거나(실패 · 글자 없음) 이미 대상 언어였으면 null.
LanguagePair? languagePairOf(Translation t) {
  final source = t.srcLang?.trim() ?? '';
  if (source.isEmpty || source.toLowerCase() == 'und') return null;
  final pair = (
    source: TranslateLanguage.normalize(source),
    target: TranslateLanguage.normalize(t.targetLang),
  );
  return pair.source == pair.target ? null : pair;
}

/// 기록에 있는 조합과 개수. 많은 것부터, 같으면 최근에 쓴 것부터([translations] 는 최근 순).
List<({LanguagePair pair, int count})> countLanguagePairs(
  List<Translation> translations,
) {
  final counts = <LanguagePair, int>{};
  for (final t in translations) {
    if (languagePairOf(t) case final pair?) {
      counts[pair] = (counts[pair] ?? 0) + 1;
    }
  }
  final recency = {for (final (i, pair) in counts.keys.indexed) pair: i};
  return [for (final e in counts.entries) (pair: e.key, count: e.value)]
    ..sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : recency[a.pair]! - recency[b.pair]!;
    });
}
