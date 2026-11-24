import '../entity/event_category.dart';
import '../entity/event_exception.dart';
import '../entity/schedule_event.dart';

/// 일정 저장소. id 와 `updatedAt` 은 호출자가 정한다.
abstract interface class ScheduleRepository {
  /// 쓰기마다 한 번 알린다.
  Stream<void> get changes;

  /// [deleted] 가 true 면 휴지통만.
  Future<List<ScheduleEvent>> events({bool deleted = false});
  Future<ScheduleEvent?> event(String id);

  /// 일정 id 별 예외(휴지통 일정 것도 포함).
  Future<Map<String, List<EventException>>> exceptions();

  /// 있으면 덮어쓴다.
  Future<void> save(ScheduleEvent e);
  Future<void> putException(EventException x);
  Future<void> removeException(String eventId, DateTime occurrenceDay);

  Future<void> trash(String id);
  Future<void> restore(String id);

  /// `deletedAt` 이 [now] 의 30일 전보다 앞선 일정을 예외까지 영구 삭제한다. 지운 수.
  Future<int> purgeTrash(DateTime now);

  Future<List<EventCategory>> categories();
  Future<void> saveCategory(EventCategory c);

  /// 기본 분류는 [StateError]. 그 분류의 일정(과 따로 고친 회차)은 기본 분류로 옮긴다.
  Future<void> deleteCategory(String id);
}
