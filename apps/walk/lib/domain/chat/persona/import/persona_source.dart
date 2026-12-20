import 'package:freezed_annotation/freezed_annotation.dart';

part 'persona_source.freezed.dart';

/// 글에서 가져오기(설계 2026-12-19 import §4)의 글 하나. 저장하지 않는다.
@freezed
class SourceDoc with _$SourceDoc {
  /// 제목. 붙여 넣은 글이면 빈 글.
  @override
  final String title;

  /// 본문(이미 HTML 을 걷어 낸 글).
  @override
  final String text;

  @override
  final DateTime? publishedAt;

  const SourceDoc({required this.title, required this.text, this.publishedAt});
}

/// 가져오기 실패의 종류.
enum PersonaFetchFailure {
  /// http · https 주소가 아니다.
  invalidUrl,

  /// 네트워크 · 시간 초과 · 서버 오류.
  unreachable,

  /// 404 · 없는 블로그.
  notFound,

  /// 그림 · 파일 · 너무 큼 · 읽지 못하는 글자.
  unsupported,

  /// 받았지만 읽을 글이 없다(비공개 · 로그인 · 본문 없음).
  empty,
}

class PersonaFetchException implements Exception {
  const PersonaFetchException(this.failure);

  final PersonaFetchFailure failure;

  @override
  String toString() => 'PersonaFetchException(${failure.name})';
}

/// 링크에서 글을 받는다. 실패는 [PersonaFetchException].
abstract interface class PersonaSourceFetcher {
  Future<List<SourceDoc>> fetch(Uri url);
}

/// 한 번에 보내는 글 수 · 글 하나 · 합계 글자 상한.
const maxSourceDocs = 15;
const maxSourceDocChars = 6000;
const maxSourceTotalChars = 40000;

/// 입력 칸의 글을 주소로. 스킴이 없거나 http 면 https 로 올린다(안드로이드가 평문을 막는다).
/// 그 밖의 스킴 · 호스트 없음 · `localhost` · 사설 · 루프백 IP 숫자 주소면 null.
Uri? parseSourceUrl(String input) {
  var text = input.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  if (!text.contains('://')) text = 'https://$text';
  final uri = Uri.tryParse(text);
  if (uri == null) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  final host = uri.host.toLowerCase();
  if (host.isEmpty || !host.contains('.') || _isLocalHost(host)) return null;
  return uri.scheme == 'https' ? uri : uri.replace(scheme: 'https', port: 443);
}

bool _isLocalHost(String host) {
  if (host == 'localhost' || host.endsWith('.localhost')) return true;
  // IPv6 숫자 주소는 받지 않는다.
  if (host.contains(':') || host.startsWith('[')) return true;
  final parts = host.split('.');
  if (parts.length != 4) return false;
  final nums = parts.map(int.tryParse).toList();
  if (nums.any((n) => n == null || n < 0 || n > 255)) return false;
  final [a!, b!, ..._] = nums;
  return a == 10 ||
      a == 127 ||
      a == 0 ||
      (a == 169 && b == 254) ||
      (a == 172 && b >= 16 && b <= 31) ||
      (a == 192 && b == 168);
}

/// 상한 안으로 자른다 — 글 수 [maxSourceDocs], 글 하나는 `min(maxSourceDocChars, maxSourceTotalChars ÷ 글 수)`
/// 로 고루 나눈다(앞 글이 자리를 다 쓰지 않게). 빈 글은 뺀다.
List<SourceDoc> clampSourceDocs(List<SourceDoc> docs) {
  final kept = [
    for (final d in docs)
      if (d.text.trim().isNotEmpty) d,
  ].take(maxSourceDocs).toList();
  if (kept.isEmpty) return const [];
  final share = maxSourceTotalChars ~/ kept.length;
  final per = share < maxSourceDocChars ? share : maxSourceDocChars;
  return [
    for (final d in kept)
      SourceDoc(
        title: d.title.trim(),
        text: _cut(d.text.trim(), per),
        publishedAt: d.publishedAt,
      ),
  ];
}

String _cut(String text, int max) {
  if (text.length <= max) return text;
  var end = max;
  // 서로게이트 쌍을 가르지 않는다.
  final unit = text.codeUnitAt(end - 1);
  if (unit >= 0xD800 && unit <= 0xDBFF) end--;
  return text.substring(0, end);
}
