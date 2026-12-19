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

  /// 저장된 코드 → 언어. 모르면 null.
  static TranslateLanguage? ofCode(String? code) {
    for (final l in values) {
      if (l.code == code) return l;
    }
    return null;
  }
}
