import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/translate/translate_language.dart';
import 'package:walk/domain/translate/translate_prompt.dart';

void main() {
  test('지시문이 스파이크 원본과 글자까지 같다', () {
    final source = File(
      'tool/translate_spike/system_prompt.md',
    ).readAsStringSync();
    expect(TranslatePrompt.system, source);
  });

  test('한국어 대상이면 한글 발음 규칙(D13)', () {
    final tail = TranslatePrompt.tail(TranslateLanguage.ko, reading: true);
    expect(tail, startsWith('Target language: Korean (ko).'));
    expect(tail, contains('Hangul'));
  });

  test('다른 대상 언어는 로마자, 끄면 read 를 뺀다', () {
    expect(
      TranslatePrompt.tail(TranslateLanguage.en, reading: true),
      contains('romanization'),
    );
    expect(
      TranslatePrompt.tail(TranslateLanguage.ja, reading: false),
      contains('Omit the "read" field.'),
    );
  });
}
