import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_search.dart';

void main() {
  final t = Translation(
    id: 't',
    createdAt: DateTime(2026),
    photoPath: '/p.jpg',
    rect: TranslateRect.full,
    targetLang: 'ko',
    model: 'm',
    status: TranslationStatus.done,
    title: '阿宗麵線',
    lines: const [
      TranslationLine.section(orig: '麵食類', tr: '면 요리'),
      TranslationLine.item(
        orig: '牛肉麵',
        tr: '우육면',
        reading: '뉴러우몐',
        desc: 'Beef noodle soup',
      ),
      TranslationLine.text(orig: '不收卡', tr: '카드 안 됨'),
    ],
  );

  test('가게 이름 · 원문 · 번역 · 읽는 법 · 설명 · 섹션 · 글에서 찾는다', () {
    for (final q in ['阿宗', '牛肉', '우육', '러우', 'beef', '면 요리', '카드']) {
      expect(matchesTranslation(t, q), isTrue, reason: q);
    }
  });

  test('대소문자 · 앞뒤 공백 무시, 없는 말 · 빈 검색어는 아니다', () {
    expect(matchesTranslation(t, '  BEEF '), isTrue);
    expect(matchesTranslation(t, '짜장'), isFalse);
    expect(matchesTranslation(t, '   '), isFalse);
  });
}
