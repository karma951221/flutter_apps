import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/translate/translate_language.dart';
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
      expect(findInTranslation(t, q), isNotNull, reason: q);
    }
  });

  test('대소문자 · 앞뒤 공백 무시, 없는 말 · 빈 검색어는 아니다', () {
    expect(findInTranslation(t, '  BEEF '), isNotNull);
    expect(findInTranslation(t, '짜장'), isNull);
    expect(findInTranslation(t, '   '), isNull);
  });

  test('맞은 줄을 보이고, 설명에서만 맞았으면 설명까지', () {
    expect(findInTranslation(t, '우육'), '牛肉麵 · 우육면');
    expect(findInTranslation(t, 'noodle'), '牛肉麵 · 우육면 · Beef noodle soup');
    expect(findInTranslation(t, '阿宗'), '阿宗麵線');
  });

  test('언어 조합 — 변형을 모으고, 많은 것 · 최근 것부터, 모르거나 같은 언어는 뺀다', () {
    Translation of(String? src, [String target = 'ko']) =>
        t.copyWith(srcLang: src, targetLang: target);
    final counted = countLanguagePairs([
      of('en-US'),
      of('ja'),
      of('zh-TW'),
      of('zh-Hant'),
      of('zh-CN'),
      of('ja', 'en'),
      of(null),
      of('und'),
      of('ko-KR'),
    ]);
    expect(
      [
        for (final (:pair, :count) in counted)
          '${pair.source}>${pair.target} $count',
      ],
      ['zh-Hant>ko 2', 'en>ko 1', 'ja>ko 1', 'zh-Hans>ko 1', 'ja>en 1'],
    );
  });

  test('언어 코드 모으기', () {
    for (final (code, expected) in [
      ('zh', 'zh-Hans'),
      ('zh-Hans-HK', 'zh-Hans'),
      ('ZH_hk', 'zh-Hant'),
      ('pt-BR', 'pt'),
      ('ko', 'ko'),
    ]) {
      expect(TranslateLanguage.normalize(code), expected, reason: code);
    }
  });
}
