/// 번역 대상 언어(설계 §9 · 기본 한국어). 순서가 고르기 시트의 순서다.
///
/// [code] 는 저장 · 요청에 쓰는 BCP-47, [englishName] 은 지시문에 넣는 이름. 화면 이름은
/// 그 언어 스스로의 이름([nativeName])이라 l10n 이 필요 없다.
enum TranslateLanguage {
  ko('ko', 'Korean', '한국어'),
  en('en', 'English', 'English'),
  ja('ja', 'Japanese', '日本語'),
  zhHans('zh-Hans', 'Simplified Chinese', '简体中文'),
  zhHant('zh-Hant', 'Traditional Chinese', '繁體中文'),
  es('es', 'Spanish', 'Español'),
  fr('fr', 'French', 'Français'),
  de('de', 'German', 'Deutsch'),
  vi('vi', 'Vietnamese', 'Tiếng Việt'),
  th('th', 'Thai', 'ไทย');

  const TranslateLanguage(this.code, this.englishName, this.nativeName);

  final String code;
  final String englishName;
  final String nativeName;

  static const fallback = ko;

  /// 모델이 준 코드의 변형(`zh-TW` · `en-US` · `ZH`)을 한 코드로 모은다. 고를 수 없는 언어면
  /// 지역을 뺀 소문자 코드(`it-IT` → `it`).
  static String normalize(String code) {
    final parts = code.trim().toLowerCase().split(RegExp('[-_]'));
    if (parts.first == 'zh') {
      final traditional = parts.any(
        const {'hant', 'tw', 'hk', 'mo'}.contains,
      );
      // 간체라고 적었으면 지역(zh-Hans-HK)보다 글자가 먼저다.
      return traditional && !parts.contains('hans')
          ? zhHant.code
          : zhHans.code;
    }
    return parts.first;
  }

  /// 저장된 코드 → 언어. 모르면 null.
  static TranslateLanguage? ofCode(String? code) {
    for (final l in values) {
      if (l.code == code) return l;
    }
    return null;
  }
}
