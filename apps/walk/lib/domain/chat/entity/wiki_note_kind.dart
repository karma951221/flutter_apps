/// 위키 메모 종류(chat DB v5 `wiki_notes.kind`). 저장값은 이름이라 순서를 바꿔도 된다.
enum WikiNoteKind {
  /// 사용자 · 자동 기억이 만든 보통 메모.
  note,

  /// '내 취향' 프로필(2026-12-16, `TasteProfiler`). 하나만 두고 위키 목록 · 색인 맨 앞에 고정한다.
  tasteProfile,
}
