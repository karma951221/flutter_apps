/// 앱 아이콘을 길게 눌러 고르는 바로가기(`res/xml/shortcuts.xml`, 번역 설계 D6).
enum AppShortcut {
  /// 도구 › 번역으로 가서 카메라를 연다.
  translate,
}

/// 앱이 바로가기로 열렸는지 — 홈 화면 위젯의 `takeLaunch` 처럼 한 번 읽으면 지운다.
abstract interface class AppShortcuts {
  /// 바로가기로 열렸으면 그것, 아니면 null. 던지지 않는다.
  Future<AppShortcut?> take();
}
