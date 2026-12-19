/// 대화 자동 기억 설정(물어보기 설정 › 위키). [ChatHistorySettings] 와 같은 prefs 에 둔다.
abstract interface class ChatMemorySettings {
  /// 대화 자동 기억 · 지난 대화 찾기(search_chats). 처음엔 켬.
  bool get autoMemory;

  Future<void> setAutoMemory(bool value);

  /// 일기 자동 기억(2026-12-16). 하루 한 번 새 일기를 위키에 반영한다. 처음엔 켬.
  bool get diaryMemory;

  Future<void> setDiaryMemory(bool value);

  /// '내 취향' 프로필(2026-12-16). 일주일에 한 번 고쳐 쓴다. 처음엔 켬 — 사용자가 그 메모를
  /// 지우면 끈다.
  bool get tasteProfile;

  Future<void> setTasteProfile(bool value);

  /// 사용자가 지운 자동 메모의 제목([memoryTitleKey] 로 맞춘 것). 최근 것이 뒤.
  /// 자동 기억이 같은 제목을 다시 만들지 않는다.
  List<String> get forgottenTitles;

  /// [title] 을 지운 제목으로 기억한다. 최대 [maxForgotten] 개(오래된 것부터 버림).
  Future<void> forget(String title);

  /// 지운 제목을 모두 잊는다(위키 모두 지우기).
  Future<void> clearForgotten();
}

const maxForgotten = 50;

final _spaces = RegExp(r'\s+');

/// 제목 비교 키 — 앞뒤 공백 · 공백 묶음 · 대소문자를 무시한다.
String memoryTitleKey(String title) =>
    title.trim().replaceAll(_spaces, ' ').toLowerCase();
