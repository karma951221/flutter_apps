import 'dart:async';

import 'package:core/core.dart';
import 'package:permission/permission.dart';
import 'package:uuid/uuid.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/alarm/permission/alarm_permissions.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/occurrence.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/entity/schedule_trash.dart';
import 'package:walk/domain/schedule/entity/wall_clock.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/domain/schedule/reminder/event_reminder_scheduler.dart';
import 'package:walk/domain/schedule/repository/schedule_repository.dart';
import 'package:walk/domain/schedule/usecase/reminder_plan.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';
import 'package:walk/domain/schedule/usecase/series_edit.dart';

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
  Recurrence? rule,
  String? rawRule,
}) => ScheduleEvent(
  id: id,
  content: content,
  rule: rule,
  rawRule: rawRule,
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

  /// [trash] 가 적는 시각.
  DateTime trashedAt = DateTime(2026);
  final _changes = StreamController<void>.broadcast(sync: true);
  Object? failure;

  /// 두면 분류 읽기가 던진다.
  Object? categoryFailure;

  /// 두면 쓰기가 던진다.
  Object? writeFailure;

  /// 두면 저장이 이것을 기다린다.
  Completer<void>? saveGate;

  /// 두면 한 건 읽기가 이것을 기다린다.
  Completer<void>? eventGate;

  /// 두면 목록 읽기가 이것을 기다린다(기다린 뒤의 일정을 돌려준다).
  Completer<void>? eventsGate;

  /// 목록을 읽을 때마다 부른다.
  void Function()? onRead;

  /// 저장한 횟수(실패 포함).
  var saves = 0;

  void notify() => _changes.add(null);

  Future<void> close() => _changes.close();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<ScheduleEvent>> events({bool deleted = false}) async {
    onRead?.call();
    await eventsGate?.future;
    if (failure case final f?) throw f;
    return [
      for (final e in stored)
        if ((e.deletedAt != null) == deleted) e,
    ];
  }

  @override
  Future<ScheduleEvent?> event(String id) async {
    await eventGate?.future;
    if (failure case final f?) throw f;
    return stored.where((e) => e.id == id).firstOrNull;
  }

  @override
  Future<Map<String, List<EventException>>> exceptions() async =>
      storedExceptions;

  @override
  Future<List<EventCategory>> categories() async {
    if (categoryFailure case final f?) throw f;
    return storedCategories;
  }

  @override
  Future<void> save(ScheduleEvent e) async {
    saves++;
    await saveGate?.future;
    if (writeFailure case final f?) throw f;
    stored
      ..removeWhere((x) => x.id == e.id)
      ..add(e);
    notify();
  }

  void _setDeleted(String id, DateTime? at) {
    if (writeFailure case final f?) throw f;
    final i = stored.indexWhere((e) => e.id == id);
    if (i >= 0) stored[i] = stored[i].copyWith(deletedAt: at);
    notify();
  }

  @override
  Future<void> trash(String id) async {
    if (stored.any((e) => e.id == id && e.deletedAt != null)) return;
    _setDeleted(id, trashedAt);
  }

  @override
  Future<void> restore(String id) async => _setDeleted(id, null);

  @override
  Future<void> deletePermanently(String id) async {
    if (writeFailure case final f?) throw f;
    stored.removeWhere((e) => e.id == id && e.deletedAt != null);
    storedExceptions.remove(id);
    notify();
  }

  @override
  Future<void> putException(EventException x) => throw UnimplementedError();

  @override
  Future<void> removeException(String eventId, DateTime occurrenceDay) =>
      throw UnimplementedError();

  @override
  Future<SeriesEditResult?> editSeries(
    String id,
    SeriesEditResult? Function(ScheduleEvent, List<EventException>) plan,
  ) async {
    final series = await event(id);
    if (series == null || series.deletedAt != null) return null;
    final r = plan(series, [...?storedExceptions[id]]);
    if (r != null && !r.isEmpty) await applySeriesEdit(r);
    return r;
  }

  @override
  Future<void> applySeriesEdit(SeriesEditResult r) async {
    if (writeFailure case final f?) throw f;
    void remove(String id, DateTime day) =>
        storedExceptions[id]?.removeWhere((x) => x.occurrenceDay == day);
    for (final (id, day) in r.removeExceptions) {
      remove(id, day);
    }
    r.removeEvents.forEach(storedExceptions.remove);
    final replaced = {...r.removeEvents, for (final e in r.upsertEvents) e.id};
    stored
      ..removeWhere((e) => replaced.contains(e.id))
      ..addAll(r.upsertEvents);
    for (final x in r.upsertExceptions) {
      remove(x.eventId, x.occurrenceDay);
      (storedExceptions[x.eventId] ??= []).add(x);
    }
    notify();
  }

  @override
  Future<bool> undo(AppliedSeriesEdit edit) async {
    final can = canUndoSeriesEdit(
      edit,
      events: stored,
      exceptions: storedExceptions.values.expand((l) => l),
    );
    if (can) await applySeriesEdit(edit.undo);
    return can;
  }

  @override
  Future<int> purgeTrash(DateTime now) async {
    if (writeFailure case final f?) throw f;
    final before = stored.length;
    stored.removeWhere(
      (e) => e.deletedAt?.isBefore(addWall(now, -kScheduleTrashKeep)) ?? false,
    );
    if (stored.length != before) notify();
    return before - stored.length;
  }

  @override
  Future<void> saveCategory(EventCategory c) async {
    if (writeFailure case final f?) throw f;
    final i = storedCategories.indexWhere((x) => x.id == c.id);
    storedCategories = [
      for (final x in storedCategories)
        if (x.id == c.id) c.copyWith(isDefault: x.isDefault) else x,
      if (i < 0) c.copyWith(isDefault: false),
    ];
    notify();
  }

  @override
  Future<void> deleteCategory(String id) async {
    if (writeFailure case final f?) throw f;
    if (id == kDefaultCategoryId) throw StateError('default');
    storedCategories = [
      for (final c in storedCategories)
        if (c.id != id) c,
    ];
    for (final (i, e) in stored.indexed) {
      if (e.content.categoryId != id) continue;
      stored[i] = e.copyWith(
        content: e.content.copyWith(categoryId: kDefaultCategoryId),
      );
    }
    notify();
  }
}

/// `id-1`, `id-2`, … 를 준다.
class SeqIds extends IdGenerator {
  SeqIds() : super(const Uuid());

  var _next = 0;

  @override
  String newId() => 'id-${++_next}';
}

class FakeSchedulePreferences implements SchedulePreferences {
  /// 두면 설정 쓰기가 던진다.
  Object? writeFailure;

  Future<void> _write(void Function() apply) async {
    if (writeFailure case final f?) throw f;
    apply();
  }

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
  Future<void> setWeekStart(int v) => _write(() => weekStart = v);

  @override
  Future<void> setLastView(ScheduleView v) => _write(() => lastView = v);

  @override
  bool todoAiEnabled = true;

  @override
  Future<void> setTodoAiEnabled(bool v) => _write(() => todoAiEnabled = v);

  @override
  ChatVendor? todoAiVendor;

  @override
  Future<void> setTodoAiVendor(ChatVendor v) => _write(() => todoAiVendor = v);

  @override
  Future<void> setDefaultTimedReminder(int? minutes) =>
      _write(() => defaultTimedReminder = minutes);

  @override
  Future<void> setDefaultAllDayReminder(int? minutes) =>
      _write(() => defaultAllDayReminder = minutes);

  @override
  Future<void> setAllDayReminderMinuteOfDay(int v) =>
      _write(() => allDayReminderMinuteOfDay = v);
}

/// 건 계획과 눌러 연 회차를 쥔 알림 경계.
class FakeEventReminderScheduler implements EventReminderScheduler {
  /// 받은 계획, 오래된 것부터(실패한 것도).
  final plans = <ReminderPlan>[];

  /// 두면 [replaceAll] 이 던진다.
  Object? failure;

  /// 두면 [replaceAll] 이 이것을 기다린다.
  Completer<void>? gate;

  /// [takeOpen] 이 한 번 돌려줄 회차.
  ({String eventId, DateTime day})? open;

  /// 두면 [takeOpen] 이 던진다.
  Object? openFailure;

  @override
  Future<void> replaceAll(ReminderPlan plan) async {
    plans.add(plan);
    await gate?.future;
    if (failure case final f?) throw f;
  }

  @override
  Future<({String eventId, DateTime day})?> takeOpen() async {
    if (openFailure case final f?) throw f;
    final taken = open;
    open = null;
    return taken;
  }
}

/// 상태를 바꿔 볼 수 있는 권한 하나.
class FakePermissionSource implements PermissionSource {
  FakePermissionSource([this.status = PermissionStatus.granted]);

  PermissionStatus status;

  /// 요청하면 이 상태가 된다.
  PermissionStatus answer = PermissionStatus.granted;
  var requests = 0;
  var settingsOpened = 0;

  /// 두면 요청이 던진다.
  Object? failure;

  @override
  Future<PermissionStatus> check() async => status;

  @override
  Future<PermissionStatus> request() async {
    requests++;
    if (failure case final f?) throw f;
    return status = answer;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

/// 알림 권한이 [notification](기본 허용)인 권한 묶음. 나머지는 허용.
AlarmPermissions fakeAlarmPermissions([FakePermissionSource? notification]) =>
    AlarmPermissions(
      notification: PermissionRequester(notification ?? FakePermissionSource()),
      exactAlarm: PermissionRequester(FakePermissionSource()),
      fullScreenIntent: PermissionRequester(FakePermissionSource()),
    );

/// 일정 알림 없이 쓰는 진짜 유스케이스.
DefaultScheduleUseCase scheduleUseCase(
  ScheduleRepository repository, {
  Clock clock = const Clock(),
  SchedulePreferences? prefs,
  EventReminderScheduler? reminders,
}) => DefaultScheduleUseCase(
  repository,
  clock,
  prefs ?? FakeSchedulePreferences(),
  reminders ?? FakeEventReminderScheduler(),
);

/// 진짜 유스케이스 위에서 펼친 범위 · 미리 알림을 맞춘 횟수를 적고, [gated] 면 [release] 할 때까지
/// 답을 미룬다.
class SpyScheduleUseCase extends DefaultScheduleUseCase {
  SpyScheduleUseCase(
    ScheduleRepository repository, [
    Clock clock = const Clock(),
  ]) : this._(repository, clock, FakeEventReminderScheduler());

  SpyScheduleUseCase._(
    ScheduleRepository repository,
    Clock clock,
    this.reminders,
  ) : super(repository, clock, FakeSchedulePreferences(), reminders);

  final FakeEventReminderScheduler reminders;

  /// 미리 알림을 맞춘 횟수(실패 포함).
  var syncs = 0;

  /// 두면 미리 알림 맞추기가 던진다.
  Object? syncFailure;

  @override
  Future<void> syncReminders() async {
    syncs++;
    if (syncFailure case final f?) throw f;
    await super.syncReminders();
  }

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
