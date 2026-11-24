import 'dart:async';

import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/domain/schedule/repository/schedule_repository.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';

EventContent eventContent({
  String title = '회의',
  String categoryId = kDefaultCategoryId,
  String place = '',
  bool allDay = false,
  required DateTime start,
  DateTime? end,
}) => EventContent(
  categoryId: categoryId,
  title: title,
  note: '',
  place: place,
  allDay: allDay,
  start: start,
  end:
      end ??
      (allDay
          ? start
          : DateTime(
              start.year,
              start.month,
              start.day,
              start.hour + 1,
              start.minute,
            )),
  reminders: const [],
);

ScheduleEvent scheduleEvent(
  EventContent content, {
  String id = 'e',
  DateTime? deletedAt,
}) => ScheduleEvent(
  id: id,
  content: content,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  deletedAt: deletedAt,
);

Occurrence occurrence(
  EventContent content, {
  String id = 'e',
  bool repeats = false,
}) => Occurrence(
  eventId: id,
  occurrenceDay: dayOf(content.start),
  content: content,
  repeats: repeats,
  overridden: false,
);

EventCategory eventCategory(
  String id, {
  String name = '업무',
  int color = 1,
  bool visible = true,
  bool isDefault = false,
}) => EventCategory(
  id: id,
  name: name,
  color: color,
  visible: visible,
  sort: 0,
  isDefault: isDefault,
);

/// 앱이 처음 만드는 기본 분류(이름은 비어 있다).
final defaultCategory = eventCategory(
  kDefaultCategoryId,
  name: '',
  color: 0,
  isDefault: true,
);

/// 메모리 저장소. [failure] 를 두면 읽기가 던진다.
class FakeScheduleRepository implements ScheduleRepository {
  final List<ScheduleEvent> stored = [];
  final Map<String, List<EventException>> storedExceptions = {};
  List<EventCategory> storedCategories = [defaultCategory];
  final _changes = StreamController<void>.broadcast(sync: true);
  Object? failure;

  void notify() => _changes.add(null);

  Future<void> close() => _changes.close();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<ScheduleEvent>> events({bool deleted = false}) async {
    if (failure case final f?) throw f;
    return [
      for (final e in stored)
        if ((e.deletedAt != null) == deleted) e,
    ];
  }

  @override
  Future<ScheduleEvent?> event(String id) async =>
      stored.where((e) => e.id == id).firstOrNull;

  @override
  Future<Map<String, List<EventException>>> exceptions() async =>
      storedExceptions;

  @override
  Future<List<EventCategory>> categories() async => storedCategories;

  @override
  Future<void> save(ScheduleEvent e) async {
    stored
      ..removeWhere((x) => x.id == e.id)
      ..add(e);
    notify();
  }

  void _setDeleted(String id, DateTime? at) {
    final i = stored.indexWhere((e) => e.id == id);
    if (i >= 0) stored[i] = stored[i].copyWith(deletedAt: at);
    notify();
  }

  @override
  Future<void> trash(String id) async => _setDeleted(id, DateTime(2026));

  @override
  Future<void> restore(String id) async => _setDeleted(id, null);

  @override
  Future<void> putException(EventException x) => throw UnimplementedError();

  @override
  Future<void> removeException(String eventId, DateTime occurrenceDay) =>
      throw UnimplementedError();

  @override
  Future<int> purgeTrash(DateTime now) => throw UnimplementedError();

  @override
  Future<void> saveCategory(EventCategory c) => throw UnimplementedError();

  @override
  Future<void> deleteCategory(String id) => throw UnimplementedError();
}

class FakeSchedulePreferences implements SchedulePreferences {
  @override
  int weekStart = DateTime.sunday;

  @override
  ScheduleView lastView = ScheduleView.month;

  @override
  int? defaultTimedReminder = 10;

  @override
  int? defaultAllDayReminder = 0;

  @override
  int allDayReminderMinuteOfDay = 540;

  @override
  Future<void> setWeekStart(int v) async => weekStart = v;

  @override
  Future<void> setLastView(ScheduleView v) async => lastView = v;

  @override
  Future<void> setDefaultTimedReminder(int? minutes) async =>
      defaultTimedReminder = minutes;

  @override
  Future<void> setDefaultAllDayReminder(int? minutes) async =>
      defaultAllDayReminder = minutes;

  @override
  Future<void> setAllDayReminderMinuteOfDay(int v) async =>
      allDayReminderMinuteOfDay = v;
}

/// 진짜 유스케이스 위에서 펼친 범위를 적고, [gated] 면 [release] 할 때까지 답을 미룬다.
class SpyScheduleUseCase extends DefaultScheduleUseCase {
  SpyScheduleUseCase(super.repository);

  final ranges = <(DateTime, DateTime)>[];
  final _gates = <Completer<void>>[];
  var gated = false;

  /// [index] 번째로 미룬 답을 푼다.
  void release(int index) => _gates[index].complete();

  @override
  Future<List<Occurrence>> occurrences(DateTime from, DateTime to) async {
    ranges.add((from, to));
    if (gated) {
      final gate = Completer<void>();
      _gates.add(gate);
      await gate.future;
    }
    return super.occurrences(from, to);
  }
}
