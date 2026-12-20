import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:xml/xml.dart';

import '../../../domain/chat/persona/import/persona_source.dart';
import 'html_text.dart';

/// 네이버 블로그 주소에서 뽑은 것 — 블로그 아이디와, 글 주소였으면 글번호.
typedef NaverBlogRef = ({String blogId, String? logNo});

final _idPattern = RegExp(r'^[A-Za-z0-9_-]{1,50}$');
final _logNoPattern = RegExp(r'^\d{5,20}$');

/// 네이버 블로그 주소면 (아이디, 글번호). 아니면 null.
/// `blog.naver.com/<아이디>[/<글번호>]` · `m.blog.naver.com/…` · `…/PostView.naver?blogId=&logNo=`.
NaverBlogRef? naverBlogRef(Uri url) {
  final host = url.host.toLowerCase();
  if (host != 'blog.naver.com' && host != 'm.blog.naver.com') return null;
  final queryId = url.queryParameters['blogId'];
  final queryLog = url.queryParameters['logNo'];
  final segments = [
    for (final s in url.pathSegments)
      if (s.isNotEmpty) s,
  ];
  if (queryId != null && _idPattern.hasMatch(queryId)) {
    return (
      blogId: queryId,
      logNo: queryLog != null && _logNoPattern.hasMatch(queryLog)
          ? queryLog
          : null,
    );
  }
  if (segments.isEmpty) return null;
  final id = segments.first;
  // `PostView.naver` 같은 경로 이름은 아이디가 아니다.
  if (id.contains('.') || !_idPattern.hasMatch(id)) return null;
  final log = segments.length > 1 && _logNoPattern.hasMatch(segments[1])
      ? segments[1]
      : null;
  return (blogId: id, logNo: log);
}

/// 링크에서 글을 받는다(설계 2026-12-19 import §4). 폰이 직접 받는다.
@LazySingleton(as: PersonaSourceFetcher)
class HttpPersonaSourceFetcher implements PersonaSourceFetcher {
  HttpPersonaSourceFetcher(
    this._client, {
    @ignoreParam Duration timeout = const Duration(seconds: 15),
    @ignoreParam Duration overall = const Duration(seconds: 45),
  }) : _timeout = timeout,
       _overall = overall;

  final http.Client _client;
  final Duration _timeout;
  final Duration _overall;

  static const maxBytes = 2 * 1024 * 1024;

  /// 네이버 본문을 이만큼 못 뽑으면 RSS 요약을 쓴다 · 일반 페이지는 읽을 글 없음.
  static const minBodyChars = 200;
  static const minSummaryChars = 30;
  static const _parallel = 4;

  static const _userAgent =
      'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0 Mobile Safari/537.36 LifeLog';

  static const _naverBody = [
    '.se-main-container',
    '#viewTypeSelector',
    '.post_ct',
    '#postViewArea',
  ];

  static const _naverDrop =
      '.se-oglink, .se-module-oglink, .se-map, .se-placesMap, .se-sticker, '
      '.se-module-sticker, .se-file, .se-video, .se-material, .se-schedule, '
      '.post_tag, .post-tag, .wrap_tag';

  @override
  Future<List<SourceDoc>> fetch(Uri url) async {
    try {
      return await _fetch(url).timeout(_overall);
    } on PersonaFetchException {
      rethrow;
    } on Object {
      throw const PersonaFetchException(PersonaFetchFailure.unreachable);
    }
  }

  Future<List<SourceDoc>> _fetch(Uri input) async {
    var url = input;
    if (url.host.toLowerCase() == 'naver.me') url = await _resolve(url);
    if (naverBlogRef(url) case final ref?) return _naverBlog(ref);
    return [await _page(url)];
  }

  /// 단축 링크의 리다이렉트를 따라간다(최대 3번).
  Future<Uri> _resolve(Uri url) async {
    var at = url;
    for (var i = 0; i < 3; i++) {
      final res = await _send(at, follow: false);
      final location = res.headers['location'];
      if (res.statusCode < 300 || res.statusCode >= 400 || location == null) {
        return at;
      }
      final next = at.resolve(location);
      if (next.scheme != 'https' && next.scheme != 'http') return at;
      at = next.scheme == 'http'
          ? next.replace(scheme: 'https', port: 443)
          : next;
      if (at.host.toLowerCase() != 'naver.me') return at;
    }
    return at;
  }

  // ── 네이버 블로그 ──────────────────────────────────────────

  Future<List<SourceDoc>> _naverBlog(NaverBlogRef ref) async {
    var items = <_RssItem>[];
    try {
      items = await _rss(ref.blogId);
    } on PersonaFetchException catch (e) {
      // RSS 가 없어도 글 주소였으면 그 글 하나는 받는다.
      if (ref.logNo == null) rethrow;
      if (e.failure == PersonaFetchFailure.unreachable) rethrow;
    }
    final wanted = <_RssItem>[
      if (ref.logNo case final log?)
        items.firstWhere(
          (i) => i.logNo == log,
          orElse: () => _RssItem(logNo: log, title: '', summary: ''),
        ),
      for (final i in items)
        if (i.logNo != ref.logNo) i,
    ].take(maxSourceDocs).toList();
    if (wanted.isEmpty) {
      throw const PersonaFetchException(PersonaFetchFailure.empty);
    }
    final docs = <SourceDoc>[];
    for (var i = 0; i < wanted.length; i += _parallel) {
      final batch = wanted.skip(i).take(_parallel);
      final results = await Future.wait(
        batch.map((item) => _naverPost(ref.blogId, item)),
      );
      docs.addAll(results.whereType<SourceDoc>());
    }
    if (docs.isEmpty) {
      throw const PersonaFetchException(PersonaFetchFailure.empty);
    }
    return docs;
  }

  Future<List<_RssItem>> _rss(String blogId) async {
    final res = await _get(Uri.https('rss.blog.naver.com', '/$blogId.xml'));
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(_decode(res));
    } on XmlException {
      throw const PersonaFetchException(PersonaFetchFailure.notFound);
    }
    final items = <_RssItem>[];
    for (final item in doc.findAllElements('item')) {
      final link = item.getElement('link')?.innerText.trim() ?? '';
      final ref = naverBlogRef(Uri.tryParse(link) ?? Uri());
      final logNo = ref?.logNo;
      if (logNo == null) continue;
      items.add(
        _RssItem(
          logNo: logNo,
          title: cleanText(item.getElement('title')?.innerText ?? ''),
          summary: fragmentText(
            item.getElement('description')?.innerText ?? '',
          ),
          publishedAt: parseRssDate(
            item.getElement('pubDate')?.innerText ?? '',
          ),
        ),
      );
    }
    return items;
  }

  /// 글 하나. 본문을 못 뽑으면 RSS 요약, 그것도 짧으면 null(뺀다).
  Future<SourceDoc?> _naverPost(String blogId, _RssItem item) async {
    String? body;
    var title = item.title;
    try {
      final res = await _get(
        Uri.https('m.blog.naver.com', '/$blogId/${item.logNo}'),
      );
      final doc = parseHtml(_decode(res));
      if (title.isEmpty) {
        title = cleanText(
          doc.querySelector('.se-title-text')?.text ??
              doc
                  .querySelector('meta[property="og:title"]')
                  ?.attributes['content'] ??
              htmlTitle(doc),
        );
      }
      body = selectedText(doc, _naverBody, drop: _naverDrop);
    } on Object {
      body = null;
    }
    if (body != null && body.length >= minBodyChars) {
      return SourceDoc(title: title, text: body, publishedAt: item.publishedAt);
    }
    if (item.summary.length >= minSummaryChars) {
      return SourceDoc(
        title: title,
        text: item.summary,
        publishedAt: item.publishedAt,
      );
    }
    return null;
  }

  // ── 일반 페이지 ────────────────────────────────────────────

  Future<SourceDoc> _page(Uri url) async {
    final res = await _get(url);
    final type = (res.headers['content-type'] ?? '').toLowerCase();
    final String text;
    var title = '';
    if (type.startsWith('text/plain')) {
      text = cleanText(_decode(res));
    } else if (type.isEmpty ||
        type.startsWith('text/html') ||
        type.startsWith('application/xhtml')) {
      final doc = parseHtml(_decode(res));
      title = htmlTitle(doc);
      text = pageText(doc);
    } else {
      throw const PersonaFetchException(PersonaFetchFailure.unsupported);
    }
    if (text.length < minBodyChars) {
      throw const PersonaFetchException(PersonaFetchFailure.empty);
    }
    return SourceDoc(title: title, text: text);
  }

  // ── HTTP ──────────────────────────────────────────────────

  Future<http.StreamedResponse> _send(Uri url, {bool follow = true}) {
    final request = http.Request('GET', url)
      ..followRedirects = follow
      ..maxRedirects = 5
      ..headers.addAll({
        'User-Agent': _userAgent,
        'Accept':
            'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        'Accept-Language': 'ko,en;q=0.8',
      });
    return _client.send(request).timeout(_timeout);
  }

  Future<_Response> _get(Uri url) async {
    final res = await _send(url);
    final status = res.statusCode;
    if (status == 404 || status == 410) {
      unawaited(res.stream.drain<void>().catchError((_) {}));
      throw const PersonaFetchException(PersonaFetchFailure.notFound);
    }
    if (status < 200 || status >= 300) {
      unawaited(res.stream.drain<void>().catchError((_) {}));
      throw const PersonaFetchException(PersonaFetchFailure.unreachable);
    }
    if ((res.contentLength ?? 0) > maxBytes) {
      unawaited(res.stream.drain<void>().catchError((_) {}));
      throw const PersonaFetchException(PersonaFetchFailure.unsupported);
    }
    final bytes = <int>[];
    await for (final chunk in res.stream.timeout(_timeout)) {
      bytes.addAll(chunk);
      if (bytes.length > maxBytes) {
        throw const PersonaFetchException(PersonaFetchFailure.unsupported);
      }
    }
    return _Response(res.headers, bytes);
  }

  /// 헤더 → `<meta charset>` → UTF-8. EUC-KR 계열 · 깨진 글자가 많으면 지원하지 않는 형식.
  static String _decode(_Response res) {
    final charset = charsetOf(res.headers['content-type'], res.bytes);
    if (charset != null &&
        RegExp(
          r'euc-?kr|cp949|ms949|ks_c_5601|windows-949|x-windows-949|iso-2022-kr',
        ).hasMatch(charset)) {
      throw const PersonaFetchException(PersonaFetchFailure.unsupported);
    }
    if (charset != null &&
        RegExp(
          r'^(iso-8859-1|latin1|us-ascii|ascii|windows-1252)$',
        ).hasMatch(charset)) {
      return latin1.decode(res.bytes, allowInvalid: true);
    }
    final text = utf8.decode(res.bytes, allowMalformed: true);
    final broken = '\uFFFD'.allMatches(text).length;
    if (broken > 10 && broken * 100 > text.length) {
      throw const PersonaFetchException(PersonaFetchFailure.unsupported);
    }
    return text;
  }
}

/// 응답의 문자셋(소문자). 헤더 → 앞 4KB 의 `<meta charset>` · `<?xml encoding>`. 없으면 null.
String? charsetOf(String? contentType, List<int> bytes) {
  final header = RegExp(
    r'charset\s*=\s*"?([A-Za-z0-9._:-]+)',
    caseSensitive: false,
  ).firstMatch(contentType ?? '');
  if (header != null) return header.group(1)!.toLowerCase();
  final head = latin1.decode(bytes.take(4096).toList(), allowInvalid: true);
  final meta = RegExp(
    r'''(?:charset|encoding)\s*=\s*["']?([A-Za-z0-9._:-]+)''',
    caseSensitive: false,
  ).firstMatch(head);
  return meta?.group(1)?.toLowerCase();
}

const _months = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

/// RSS `pubDate`(`Thu, 18 Dec 2026 21:10:00 +0900`). 못 읽으면 null.
DateTime? parseRssDate(String raw) {
  final m = RegExp(
    r'(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|GMT|UTC|Z)?',
  ).firstMatch(raw);
  if (m == null) return null;
  final month = _months[m.group(2)!.toLowerCase()];
  if (month == null) return null;
  final utc = DateTime.utc(
    int.parse(m.group(3)!),
    month,
    int.parse(m.group(1)!),
    int.parse(m.group(4)!),
    int.parse(m.group(5)!),
    int.parse(m.group(6) ?? '0'),
  );
  final zone = m.group(7);
  if (zone == null || !zone.startsWith(RegExp(r'[+-]'))) return utc;
  final sign = zone.startsWith('-') ? -1 : 1;
  final offset = Duration(
    hours: int.parse(zone.substring(1, 3)),
    minutes: int.parse(zone.substring(3, 5)),
  );
  return utc.subtract(offset * sign);
}

class _RssItem {
  _RssItem({
    required this.logNo,
    required this.title,
    required this.summary,
    this.publishedAt,
  });

  final String logNo;
  final String title;
  final String summary;
  final DateTime? publishedAt;
}

class _Response {
  _Response(this.headers, this.bytes);

  final Map<String, String> headers;
  final List<int> bytes;
}
