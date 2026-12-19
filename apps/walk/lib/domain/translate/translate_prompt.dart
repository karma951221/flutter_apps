import 'translate_language.dart';

/// 번역 요청의 지시문 — 설계 §5.
///
/// [system] 은 `tool/translate_spike/system_prompt.md` 와 **글자까지 같아야 한다**
/// (`test/domain/translate/translate_prompt_test.dart` 가 확인). 지시문을 고칠 때는 그 파일을 고치고
/// 스파이크로 확인한 뒤 여기에 옮긴다. 바뀌는 값(대상 언어 · 읽는 법)은 [tail] 로 사용자 말 끝에 둔다.
abstract final class TranslatePrompt {
  static const system = r'''
You translate text in a photo for a traveler. The photo is a crop the user framed; read only what is in it.

Detect the source language yourself. Translate into the target language given at the end.

Output JSON Lines only: one JSON object per line, no code fences, no prose before or after. Emit lines in reading order as soon as you know them.

1. First line, always:
   {"t":"meta","src":"<BCP-47 of the main source language, e.g. zh-Hant>","kind":"menu|text|mixed","title":"<shop or menu name in the source, or empty>","cur":"<ISO 4217 code the prices are most likely in, or empty>"}
2. A section heading inside the menu (e.g. 麵食類, Drinks), before its items:
   {"t":"section","orig":"<exact source text>","tr":"<translation>"}
3. For each dish or product on a menu (kind menu or mixed):
   {"t":"item","orig":"<exact source text>","read":"<how to say it, see the reading rule at the end>","tr":"<name in the target language>","desc":"<0-2 sentences in the target language>","price":"<price exactly as printed, or empty>"}
4. For other text (notices, signs, labels):
   {"t":"text","orig":"<exact source text>","tr":"<translation>"}
5. Last line:
   {"t":"end","note":"<one short note in the target language if something was unreadable, else empty>"}

Special cases, each as the only line after meta:
- The text is already in the target language: {"t":"same"}
- There is no readable text: {"t":"none","reason":"<short reason in the target language>"}

Rules:
- Keep "orig" exactly as printed (same script, traditional vs simplified unchanged).
- "tr": the established name in the target language if one exists, otherwise a short descriptive name. Do not add a transliteration in parentheses; how to say it goes only in "read".
- "desc": what it is, main ingredients and anything a visitor would want to know first (spicy, raw, pork, seafood, offal). Leave it empty if "tr" already says it all, or if you are not sure what the dish is. Never guess.
- "price": copy the digits and any symbol as printed. Do not convert or add a currency.
- The photo may be tilted. Pair each name with the price on the same printed row.
- Do not merge or skip items. Do not invent items or prices that are not visible.
- Escape quotes inside strings. One object per line.
''';

  /// 사용자 말 — 대상 언어와 읽는 법 규칙(D13: 한국어면 한글 발음). 스파이크 `tail()` 과 같다.
  static String tail(TranslateLanguage target, {required bool reading}) {
    final String read;
    if (!reading) {
      read = 'Omit the "read" field.';
    } else if (target == TranslateLanguage.ko) {
      read =
          'Reading rule: write "read" in Hangul as the source is pronounced locally '
          '(e.g. 牛肉麵 -> 뉴러우몐, 小籠包 -> 샤오룽바오, 唐揚げ -> 가라아게), '
          'no tone marks or romanization.';
    } else {
      read =
          'Reading rule: write "read" in romanization '
          '(pinyin with tone marks for Chinese, romaji for Japanese).';
    }
    return 'Target language: ${target.englishName} (${target.code}). $read';
  }
}
