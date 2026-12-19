/// AI 모드 입력 줄의 말로 하기(음성 인식). 폰의 음성 인식기를 쓴다 — 마이크 권한은 처음 시작할 때 묻는다.
abstract interface class SpeechInput {
  /// 듣기를 시작한다. 알아들은 말을 [onWords] 로 흘리고([done] 이면 끝난 문장), 듣기가 끝나면(말을 멈춤 ·
  /// 오류 · [stop]) [onEnd] 를 한 번 부른다. 쓸 수 없으면(권한 거절 · 인식기 없음) 시작하지 않고 false.
  Future<bool> start({
    required void Function(String words, bool done) onWords,
    required void Function() onEnd,
  });

  /// 듣기를 멈춘다. 듣고 있지 않으면 아무것도 하지 않는다.
  Future<void> stop();
}
