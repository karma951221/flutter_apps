/// 키보드(IME) inset 다시 맞추기(안드로이드).
///
/// 한글처럼 조합 중인 글을 보내며 입력칸을 비우면 엔진이 IME 를 다시 시작(`restartInput`)하고,
/// 일부 키보드(Samsung)는 그때 숨었다 다시 뜨는 애니메이션을 겹쳐 낸다. 엔진의 inset 동기화가
/// 그 사이 옛 값(키보드 높이)을 마지막으로 보내면 키보드가 내려가도 화면이 돌아오지 않는다.
/// 보낸 뒤 이것을 부르면 네이티브가 지금 창의 insets 를 몇 번 나눠 다시 보낸다.
abstract interface class KeyboardInsets {
  Future<void> resync();
}
