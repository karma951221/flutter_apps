import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:walk/data/chat/persona/http_persona_source_fetcher.dart';
import 'package:walk/domain/chat/persona/import/persona_source.dart';

http.Response _ok(String body, {String type = 'text/html; charset=utf-8'}) =>
    http.Response.bytes(
      utf8.encode(body),
      200,
      headers: {'content-type': type},
    );

String _rss(List<(String logNo, String title, String summary)> items) =>
    '''<?xml version="1.0" encoding="UTF-8"?><rss version="2.0"><channel><title>블로그</title>
${items.map((i) => '<item><title><![CDATA[${i.$2}]]></title>'
        '<link>https://blog.naver.com/karma/${i.$1}?fromRss=true&amp;trackingCode=rss</link>'
        '<description><![CDATA[<p>${i.$3}</p>]]></description>'
        '<pubDate>Thu, 18 Dec 2026 21:10:00 +0900</pubDate></item>').join()}
</channel></rss>''';

String _post(String body) =>
    '<html><body><div class="se-main-container"><p>$body</p>'
    '<div class="se-oglink">카드</div></div><div class="comments">댓글</div></body></html>';

Matcher _fails(PersonaFetchFailure f) => throwsA(
  isA<PersonaFetchException>().having((e) => e.failure, 'failure', f),
);

void main() {
  group('naverBlogRef', () {
    test('아이디 · 글번호 · 모바일 · PostView 쿼리', () {
      expect(naverBlogRef(Uri.parse('https://blog.naver.com/karma')), (
        blogId: 'karma',
        logNo: null,
      ));
      expect(
        naverBlogRef(
          Uri.parse('https://m.blog.naver.com/karma/223456789012?x=1'),
        ),
        (blogId: 'karma', logNo: '223456789012'),
      );
      expect(
        naverBlogRef(
          Uri.parse(
            'https://blog.naver.com/PostView.naver?blogId=karma&logNo=223456789012',
          ),
        ),
        (blogId: 'karma', logNo: '223456789012'),
      );
    });

    test('네이버 블로그가 아니거나 경로 이름이면 null', () {
      expect(naverBlogRef(Uri.parse('https://example.com/karma')), isNull);
      expect(naverBlogRef(Uri.parse('https://blog.naver.com/')), isNull);
      expect(
        naverBlogRef(Uri.parse('https://blog.naver.com/PostList.naver')),
        isNull,
      );
    });
  });

  test('parseRssDate 는 시간대를 UTC 로 맞춘다', () {
    expect(
      parseRssDate('Thu, 18 Dec 2026 21:10:00 +0900'),
      DateTime.utc(2026, 12, 18, 12, 10),
    );
    expect(parseRssDate('어제'), isNull);
  });

  test('charsetOf: 헤더 → meta → 없음', () {
    expect(charsetOf('text/html; charset=EUC-KR', const []), 'euc-kr');
    expect(
      charsetOf('text/html', utf8.encode('<meta charset="utf-8">')),
      'utf-8',
    );
    expect(charsetOf(null, const []), isNull);
  });

  group('네이버 블로그', () {
    final long = '나는 주말마다 산에 간다. ' * 20;

    test('RSS 최근 글마다 모바일 본문을 받고, 본문이 짧으면 RSS 요약을 쓴다', () async {
      final asked = <String>[];
      final client = MockClient((req) async {
        asked.add(req.url.toString());
        expect(req.headers['User-Agent'], contains('LifeLog'));
        return switch (req.url.toString()) {
          'https://rss.blog.naver.com/karma.xml' => _ok(
            _rss([
              ('111111', '산', '요약1'),
              ('222222', '짧은 글', '이 글은 비공개라 요약만 보이는 글입니다. RSS 요약은 이만큼 길어야 씁니다.'),
              ('333333', '빈 글', '짧음'),
            ]),
            type: 'text/xml; charset=utf-8',
          ),
          'https://m.blog.naver.com/karma/111111' => _ok(_post(long)),
          _ => _ok('<html><body>이웃공개 글입니다</body></html>'),
        };
      });
      final docs = await HttpPersonaSourceFetcher(
        client,
      ).fetch(Uri.parse('https://blog.naver.com/karma'));

      expect(docs, hasLength(2));
      expect(docs.first.title, '산');
      expect(docs.first.text, long.trim());
      expect(docs.first.text, isNot(contains('카드')));
      expect(docs.first.publishedAt, DateTime.utc(2026, 12, 18, 12, 10));
      expect(docs.last.text, startsWith('이 글은 비공개'));
      expect(asked, contains('https://m.blog.naver.com/karma/333333'));
    });

    test('글 주소면 그 글을 맨 앞에(최근 글 밖이어도), RSS 가 없어도 그 글은 받는다', () async {
      var rss = true;
      final client = MockClient((req) async {
        final url = req.url.toString();
        if (url == 'https://rss.blog.naver.com/karma.xml') {
          return rss
              ? _ok(_rss([('111111', '최근', '요약')]))
              : http.Response('', 404);
        }
        if (url == 'https://m.blog.naver.com/karma/999999') {
          return _ok(_post('옛 글 $long'));
        }
        return _ok(_post(long));
      });
      final fetcher = HttpPersonaSourceFetcher(client);
      final url = Uri.parse('https://blog.naver.com/karma/999999');

      final docs = await fetcher.fetch(url);
      expect(docs, hasLength(2));
      expect(docs.first.text, startsWith('옛 글'));

      rss = false;
      final only = await fetcher.fetch(url);
      expect(only.single.text, startsWith('옛 글'));
      await expectLater(
        fetcher.fetch(Uri.parse('https://blog.naver.com/karma')),
        _fails(PersonaFetchFailure.notFound),
      );
    });

    test('naver.me 단축 링크를 따라간다', () async {
      final client = MockClient((req) async {
        final url = req.url.toString();
        if (url == 'https://naver.me/abc') {
          return http.Response(
            '',
            302,
            headers: {'location': 'https://blog.naver.com/karma/111111'},
          );
        }
        if (url.startsWith('https://rss')) return http.Response('', 404);
        return _ok(_post(long));
      });
      final docs = await HttpPersonaSourceFetcher(
        client,
      ).fetch(Uri.parse('https://naver.me/abc'));
      expect(docs.single.text, long.trim());
    });

    test('글이 하나도 없으면 empty', () async {
      final client = MockClient(
        (req) async => _ok(_rss(const []), type: 'text/xml'),
      );
      await expectLater(
        HttpPersonaSourceFetcher(
          client,
        ).fetch(Uri.parse('https://blog.naver.com/karma')),
        _fails(PersonaFetchFailure.empty),
      );
    });
  });

  group('일반 페이지', () {
    final body = '좋아하는 것들에 대해 쓴 글. ' * 20;

    Future<List<SourceDoc>> fetchWith(http.Response res) =>
        HttpPersonaSourceFetcher(
          MockClient((_) async => res),
        ).fetch(Uri.parse('https://example.com/post'));

    test('HTML 본문과 제목 · 일반 글', () async {
      final docs = await fetchWith(
        _ok(
          '<html><title>내 글</title><body><article><p>$body</p></article></body></html>',
        ),
      );
      expect(docs.single.title, '내 글');
      expect(docs.single.text, body.trim());

      final plain = await fetchWith(
        _ok(body, type: 'text/plain; charset=utf-8'),
      );
      expect(plain.single.text, body.trim());
    });

    test(
      '짧은 본문은 empty · 그림은 unsupported · 404 는 notFound · 500 은 unreachable',
      () async {
        await expectLater(
          fetchWith(_ok('<p>짧음</p>')),
          _fails(PersonaFetchFailure.empty),
        );
        await expectLater(
          fetchWith(
            http.Response.bytes(
              [1, 2, 3],
              200,
              headers: {'content-type': 'image/png'},
            ),
          ),
          _fails(PersonaFetchFailure.unsupported),
        );
        await expectLater(
          fetchWith(http.Response('', 404)),
          _fails(PersonaFetchFailure.notFound),
        );
        await expectLater(
          fetchWith(http.Response('', 500)),
          _fails(PersonaFetchFailure.unreachable),
        );
      },
    );

    test('EUC-KR 선언 · 2MB 넘음은 unsupported', () async {
      await expectLater(
        fetchWith(_ok('<p>$body</p>', type: 'text/html; charset=euc-kr')),
        _fails(PersonaFetchFailure.unsupported),
      );
      await expectLater(
        fetchWith(
          http.Response.bytes(
            List.filled(HttpPersonaSourceFetcher.maxBytes + 1, 0x61),
            200,
            headers: {'content-type': 'text/plain'},
          ),
        ),
        _fails(PersonaFetchFailure.unsupported),
      );
    });

    test('네트워크 오류 · 시간 초과는 unreachable', () async {
      await expectLater(
        HttpPersonaSourceFetcher(
          MockClient((_) async => throw http.ClientException('down')),
        ).fetch(Uri.parse('https://example.com')),
        _fails(PersonaFetchFailure.unreachable),
      );
      await expectLater(
        HttpPersonaSourceFetcher(
          MockClient((_) => Future.delayed(const Duration(seconds: 5))),
          timeout: const Duration(milliseconds: 20),
          overall: const Duration(milliseconds: 50),
        ).fetch(Uri.parse('https://example.com')),
        _fails(PersonaFetchFailure.unreachable),
      );
    });
  });
}
