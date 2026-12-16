/// 일기 자동 기억 · 취향 프로필이 언제 돌았고 어디까지 정리했는지(2026-12-16). 기기 몫이라 백업에
/// 담지 않는다 — 복원한 기기에서는 처음처럼 최근 일기부터 다시 본다.
abstract interface class MemorySchedule {
  /// 일기 자동 기억을 마지막으로 시도한 때(성공 · 실패 모두). 하루 한 번 규칙이 본다.
  DateTime? get diaryTriedAt;

  Future<void> setDiaryTriedAt(DateTime at);

  /// 여기까지(이 updatedAt 이하) 고치거나 쓴 일기는 정리했다. null 이면 아직 한 번도 안 돌았다.
  DateTime? get diaryWatermark;

  Future<void> setDiaryWatermark(DateTime at);

  /// 취향 프로필을 마지막으로 시도한 때. null 이면 다음 기회에 돈다.
  DateTime? get tasteTriedAt;

  Future<void> setTasteTriedAt(DateTime? at);
}
