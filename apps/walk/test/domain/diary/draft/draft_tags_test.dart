import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/diary/draft/draft_tags.dart';

void main() {
  group('split', () {
    test('끝 줄의 해시태그를 떼고 다듬는다(앞 # 빼기 · 소문자 · 중복 제거)', () {
      final r = DraftTags.split('가을 산책을 했다.\n\n#산책 #Autumn #산책  #단풍\n');

      expect(r.body, '가을 산책을 했다.');
      expect(r.tags, ['산책', 'autumn', '단풍']);
    });

    test('쉼표로 나눠도 받는다', () {
      expect(DraftTags.split('글\n#a, #b').tags, ['a', 'b']);
    });

    test('최대 개수까지만', () {
      final r = DraftTags.split('글\n#a #b #c #d #e #f #g');

      expect(r.tags, ['a', 'b', 'c', 'd', 'e']);
      expect(DraftTags.max, 5);
    });

    test('태그 줄이 없으면 글 그대로 · 태그 없음', () {
      final r = DraftTags.split('  그냥 글이다.\n둘째 줄  ');

      expect(r.body, '그냥 글이다.\n둘째 줄');
      expect(r.tags, isEmpty);
    });

    test('본문과 섞인 줄(#가 아닌 낱말이 있다)은 태그 줄이 아니다', () {
      final r = DraftTags.split('글\n#산책 좋았다');

      expect(r.body, '글\n#산책 좋았다');
      expect(r.tags, isEmpty);
    });

    test('마크다운 제목처럼 "# 낱말" 은 태그 줄이 아니다', () {
      expect(DraftTags.split('글\n# 제목').tags, isEmpty);
    });

    test('30자를 넘거나 빈 태그는 버린다', () {
      final long = '#${'가' * 31}';

      final r = DraftTags.split('글\n$long # #ok');

      expect(r.body, '글');
      expect(r.tags, ['ok']);
    });

    test('태그 줄만 있으면 본문이 빈다', () {
      final r = DraftTags.split('#a #b');

      expect(r.body, '');
      expect(r.tags, ['a', 'b']);
    });
  });

  group('visible', () {
    test('끝 줄이 #으로 시작하면 가린다', () {
      expect(DraftTags.visible('글이다.\n\n#산'), '글이다.');
      expect(DraftTags.visible('#a'), '');
    });

    test('아니면 그대로', () {
      expect(DraftTags.visible('글이다.\n둘째'), '글이다.\n둘째');
      expect(DraftTags.visible('글 #산책'), '글 #산책');
    });
  });
}
