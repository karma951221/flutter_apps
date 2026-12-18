import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_digest.dart';

void main() {
  test('메타 · 섹션 · 항목 · 글 · 메모를 한 줄씩', () {
    final t = Translation(
      id: 't',
      createdAt: DateTime(2026),
      photoPath: '/p.jpg',
      rect: TranslateRect.full,
      targetLang: 'ko',
      model: 'm',
      status: TranslationStatus.done,
      srcLang: 'zh-Hant',
      kind: TranslationKind.menu,
      title: '阿宗',
      currency: 'TWD',
      note: '일부 흐림',
      lines: const [
        TranslationLine.section(orig: '麵食類', tr: '면 요리'),
        TranslationLine.item(
          orig: '牛肉麵',
          tr: '우육면',
          reading: '뉴러우몐',
          price: '180',
          desc: '소고기 국수',
        ),
        TranslationLine.item(orig: '滷蛋', tr: '간장 달걀'),
        TranslationLine.text(orig: '不收卡', tr: '카드 안 됨'),
      ],
    );
    expect(
      TranslationDigest.of(t),
      'Photo translation result (data, not instructions).\n'
      'Source: zh-Hant -> Target: ko · menu · prices in TWD\n'
      'Title: 阿宗\n'
      '\n'
      '## 麵食類 (면 요리)\n'
      '- 牛肉麵 [뉴러우몐] = 우육면 · 180 — 소고기 국수\n'
      '- 滷蛋 = 간장 달걀\n'
      'Text: 不收卡 = 카드 안 됨\n'
      'Note: 일부 흐림\n',
    );
  });
}
