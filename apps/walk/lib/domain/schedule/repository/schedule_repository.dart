import '../entity/event_category.dart';
import '../entity/event_exception.dart';
import '../entity/schedule_event.dart';
import '../entity/schedule_trash.dart';
import '../usecase/series_edit.dart';

/// 일정 저장소. id 와 `updatedAt` 은 호출자가 정한다.
abstract interface class ScheduleRepository {
  /// 쓰기마다 한 번 알린다.
  Stream<void> get changes;

  /// [deleted] 가 true 면 휴지통만. 읽을 수 없는 행은 뺀다.
  Future<List<ScheduleEvent>> events({bool deleted = false});
  Future<ScheduleEvent?> event(String id);

  /// 일정 id 별 예외(휴지통 일정 것도 포함). 읽을 수 없는 행은 뺀다.
  Future<Map<String, List<EventException>>> exceptions();

  /// 있으면 덮어쓴다.
  Future<void> save(ScheduleEvent e);
  Future<void> putException(EventException x);
  Future<void> removeException(String eventId, DateTime occurrenceDay);

  /// 지금 저장된 시리즈와 그 예외로 [plan] 이 낸 것을 한 트랜잭션으로 쓰고 그것을 돌려준다 — 읽기와
  /// 쓰기 사이에 다른 쓰기가 끼지 않는다. 일정이 없거나 휴지통에 있으면 [plan] 을 부르지 않고 null.
  /// [plan] 이 null 이나 빈 것을 주면 쓰지 않는다.
  Future<SeriesEditResult?> editSeries(
    String id,
    SeriesEditResult? Function(
      ScheduleEvent series,
      List<EventException> exceptions,
    )
    plan,
  );

  /// [r] 을 한 트랜잭션으로 쓴다 — 빼는 것이 먼저, 넣는 것이 나중. 실패하면 아무것도 쓰지 않는다.
  Future<void> applySeriesEdit(SeriesEditResult r);

  /// [edit] 를 쓴 뒤로 그 행들이 그대로면([canUndoSeriesEdit]) 되돌리고 true. 바뀌었으면 쓰지 않고
  /// false. 한 트랜잭션이다.
  Future<bool> undo(AppliedSeriesEdit edit);

  /// 이미 휴지통에 있으면 그대로 둔다(30일은 처음 지운 때부터).
  Future<void> trash(String id);
  Future<void> restore(String id);

  /// 휴지통의 일정 [id] 를 예외까지 영구 삭제한다. 휴지통에 없으면 아무것도 하지 않는다.
  Future<void> deletePermanently(String id);

  /// 휴지통에 든 지 [kScheduleTrashKeep] 이 지난 일정을 예외까지 영구 삭제한다. 지운 수.
  Future<int> purgeTrash(DateTime now);

  Future<List<EventCategory>> categories();

  /// 있으면 덮어쓴다. `isDefault` 는 저장된 것을 지킨다 — 새 분류는 기본이 될 수 없다.
  Future<void> saveCategory(EventCategory c);

  /// 기본 분류는 [StateError]. 그 분류의 일정(과 따로 고친 회차)은 기본 분류로 옮긴다.
  Future<void> deleteCategory(String id);
}
