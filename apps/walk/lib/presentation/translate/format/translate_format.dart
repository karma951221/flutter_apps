import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translate_language.dart';
import '../../../domain/translate/translation.dart';
import '../../../domain/translate/translation_search.dart';

/// 언어 코드 → 화면 이름. 고를 수 있는 언어면 그 언어 스스로의 이름, 아니면 코드 그대로.
String translateLanguageName(String? code) {
  if (code == null || code.isEmpty) return '?';
  return TranslateLanguage.ofCode(
        TranslateLanguage.normalize(code),
      )?.nativeName ??
      code;
}

/// 언어 조합 칩 — `日本語 → 한국어`.
String languagePairLabel(LanguagePair pair) =>
    '${translateLanguageName(pair.source)} → ${translateLanguageName(pair.target)}';

String? translateKindLabel(AppLocalizations l10n, TranslationKind? kind) =>
    switch (kind) {
      TranslationKind.menu => l10n.walkTranslateKindMenu,
      TranslationKind.text => l10n.walkTranslateKindText,
      TranslationKind.mixed => l10n.walkTranslateKindMixed,
      null => null,
    };

/// 결과 머리 · 기록 행의 한 줄 — `繁體中文 → 한국어 · 메뉴판`.
String translateHeadline(AppLocalizations l10n, Translation t) {
  final parts = [
    '${translateLanguageName(t.srcLang)} → ${translateLanguageName(t.targetLang)}',
    ?translateKindLabel(l10n, t.kind),
  ];
  return parts.join(' · ');
}

/// 기록 행의 시각 — 로캘 날짜 + 시각.
String translateWhen(String locale, DateTime at) =>
    '${DateFormat.MMMd(locale).format(at)} ${DateFormat.Hm(locale).format(at)}';
