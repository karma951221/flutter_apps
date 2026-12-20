/// "AI가 아는 나" 설정(물어보기 설정 › AI가 아는 나).
abstract interface class PersonaSettings {
  /// 대화에서 배우기 — 끄면 배우지도 싣지도 않는다. 처음엔 켬.
  bool get learn;

  Future<void> setLearn(bool value);

  /// 사용자가 지운 항목 글([personaTextKey] 로 맞춘 것). 최근 것이 뒤. 다시 배우지 않는다.
  List<String> get forgotten;

  /// [text] 를 지운 글로 기억한다. 최대 [maxForgottenTraits] 개(오래된 것부터 버림).
  Future<void> forget(String text);

  /// 지운 글에서 뺀다(되돌리기).
  Future<void> unforget(String text);

  /// 글에서 가져오기 전송 확인을 받았나(설계 import §3). 처음엔 false.
  bool get importConsented;

  Future<void> setImportConsented();
}

const maxForgottenTraits = 50;
