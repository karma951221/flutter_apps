import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/persona/import/persona_source.dart';

void main() {
  group('parseSourceUrl', () {
    test('스킴이 없으면 https, http 는 https 로 올린다', () {
      expect(
        parseSourceUrl(' blog.naver.com/karma ').toString(),
        'https://blog.naver.com/karma',
      );
      expect(
        parseSourceUrl('http://example.com/a?b=1').toString(),
        'https://example.com/a?b=1',
      );
      expect(
        parseSourceUrl('https://example.com/x').toString(),
        'https://example.com/x',
      );
    });

    test('다른 스킴 · 공백 · 호스트 없음 · 로컬 · 사설 IP 는 받지 않는다', () {
      for (final bad in [
        '',
        'ftp://example.com',
        'javascript:alert(1)',
        'file:///etc/passwd',
        'hello world',
        'localhost/x',
        'http://127.0.0.1/a',
        'http://192.168.0.1',
        'http://10.0.0.5',
        'http://172.20.1.1',
        'http://169.254.1.1',
        'http://[::1]/',
        'nohost',
      ]) {
        expect(parseSourceUrl(bad), isNull, reason: bad);
      }
      expect(parseSourceUrl('http://8.8.8.8/a'), isNotNull);
    });
  });

  group('clampSourceDocs', () {
    test('빈 글은 빼고 최대 15개', () {
      final docs = [
        const SourceDoc(title: '', text: '  '),
        for (var i = 0; i < 20; i++) SourceDoc(title: 't$i', text: '글 $i'),
      ];
      final out = clampSourceDocs(docs);
      expect(out, hasLength(maxSourceDocs));
      expect(out.first.title, 't0');
    });

    test('글 하나는 6,000자, 여러 글이면 합계를 고루 나눈다', () {
      final one = clampSourceDocs([SourceDoc(title: '', text: 'a' * 50000)]);
      expect(one.single.text.length, maxSourceDocChars);

      final many = clampSourceDocs([
        for (var i = 0; i < 10; i++) SourceDoc(title: '', text: 'b' * 9000),
      ]);
      expect(many, hasLength(10));
      expect(many.every((d) => d.text.length == 4000), isTrue);
      final total = many.fold<int>(0, (n, d) => n + d.text.length);
      expect(total, lessThanOrEqualTo(maxSourceTotalChars));
    });

    test('서로게이트 쌍을 가르지 않는다', () {
      final text = '${'a' * (maxSourceDocChars - 1)}😀';
      final out = clampSourceDocs([SourceDoc(title: '', text: text)]);
      expect(out.single.text.endsWith('a'), isTrue);
    });
  });
}
