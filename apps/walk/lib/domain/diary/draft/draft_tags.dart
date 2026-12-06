import '../entity/tag_name.dart';

/// 초안 끝의 해시태그 줄(해시태그 자동 달기). 순수 함수.
///
/// 모델은 본문 뒤 마지막 줄에 `#산책 #가을` 처럼 해시태그만 적는다. 그 줄을 떼어
/// [TagName.normalize] 로 다듬는다. 마지막 줄이 해시태그만으로 이뤄지지 않았으면(태그가 없거나
/// 본문과 섞였거나) 태그 줄로 보지 않고 글을 그대로 둔다 — 이상한 응답은 조용히 무시한다.
abstract final class DraftTags {
  /// 초안 한 번에 붙이는 태그 상한.
  static const max = 5;

  /// 프롬프트에 싣는 자주 쓴 태그 수.
  static const frequentLimit = 10;

  /// 다 받은 글 → 본문(앞뒤 공백 없음) · 태그(정규화 · 중복 제거 · 최대 [max]).
  static ({String body, List<String> tags}) split(String raw) {
    final text = raw.trimRight();
    final cut = text.lastIndexOf('\n');
    final lastLine = text.substring(cut + 1);
    final tags = _tagsOf(lastLine);
    if (tags == null) return (body: raw.trim(), tags: const []);
    final body = cut < 0 ? '' : text.substring(0, cut).trim();
    return (body: body, tags: tags);
  }

  /// 받는 중인 글에서 끝의 태그 줄(쓰는 중일 수 있다)을 가린다 — 글 칸에 잠깐 보였다 사라지지 않게.
  /// 마지막 줄이 `#` 으로 시작하면 그 줄을 뺀다.
  static String visible(String partial) {
    final cut = partial.lastIndexOf('\n');
    final lastLine = partial.substring(cut + 1);
    if (!lastLine.trimLeft().startsWith('#')) return partial;
    return cut < 0 ? '' : partial.substring(0, cut).trimRight();
  }

  /// 줄이 `#이름` 토큰(공백 · 쉼표로 나뉨)으로만 이뤄졌으면 다듬은 태그들. 아니면 null.
  static List<String>? _tagsOf(String line) {
    final tokens = line
        .split(RegExp(r'[\s,，、]+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.isEmpty || tokens.any((t) => !t.startsWith('#'))) return null;
    final tags = <String>[];
    for (final token in tokens) {
      final name = TagName.normalize(token);
      if (name == null || tags.contains(name)) continue;
      tags.add(name);
      if (tags.length == max) break;
    }
    return tags;
  }
}
