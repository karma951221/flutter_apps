import '../chat/chat_vendor.dart';

/// 작성 화면 안 "AI로 채우기"의 켬/끔 · 동의(전역, 기능마다 따로 두지 않는다).
abstract interface class AiFillSettings {
  /// 화면 안 진입을 보일까. 처음엔 켬. 동의에서 '안 함' 이면 끈다(물어보기 설정에서 다시 켠다).
  bool get enabled;

  Future<void> setEnabled(bool on);

  /// 화면 안 진입으로 보내도 된다고 동의한 벤더. 없으면 null.
  ChatVendor? get consentedVendor;

  Future<void> setConsentedVendor(ChatVendor vendor);
}
