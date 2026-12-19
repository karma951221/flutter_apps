import '../chat/chat_vendor.dart';
import 'translate_language.dart';

/// 번역 설정 · 동의(설계 §4 · §5 · §9 D4 · D7 · D8).
abstract interface class TranslateSettings {
  /// 대상 언어. 기본 한국어.
  TranslateLanguage get target;

  Future<void> setTarget(TranslateLanguage language);

  /// "정확하게" — 끄면(기본) 빠른 초안 모델, 켜면 상위 모델(D4).
  bool get accurate;

  Future<void> setAccurate(bool on);

  /// 메뉴 항목에 읽는 법을 받을까. 기본 켬(D8).
  bool get reading;

  Future<void> setReading(bool on);

  /// 데이터 절약 — 사진을 작게 보낸다(D7). 기본 끔.
  bool get dataSaver;

  Future<void> setDataSaver(bool on);

  /// 사진 번역으로 보내도 된다고 동의한 벤더(자체 동의 — 물어보기 동의와 따로, 설계 §5).
  ChatVendor? get consentedVendor;

  Future<void> setConsentedVendor(ChatVendor vendor);
}
