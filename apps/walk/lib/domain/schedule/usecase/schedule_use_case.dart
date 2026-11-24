import 'dart:developer';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/event_category.dart';
import '../entity/occurrence.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';
import '../repository/schedule_repository.dart';
import 'occurrences.dart';

/// 일정 화면 · 작성 화면이 쓰는 일. 저장소의 예외는 그대로 올린다.
abstract interface class ScheduleUseCase {
  /// 일정 · 분류가 바뀔 때마다 알린다.
  Stream<void> get changes;

  /// [from, to) 날짜 범위와 겹치는 회차, 시작 순. 숨긴 분류는 뺀다. 최대 [maxExpandDays]일.
  Future<List<Occurrence>> occurrences(DateTime from, DateTime to);

  /// 휴지통 밖의 일정이 하나라도 있는지(숨긴 분류 포함). 첫 사용 안내가 쓴다.
  Future<bool> hasAnyEvent();

  Future<List<EventCategory>> categories();
  Future<ScheduleEvent?> event(String id);

  /// [day] 를 원래 시작 날짜로 갖는 회차([occurrenceOn]). 숨긴 분류도 본다.
  /// 일정이 없거나 휴지통에 있거나 지운 회차면 null.
  Future<Occurrence?> occurrence(String eventId, DateTime day);

  /// 새 일정 · 홑 일정을 저장한다(있으면 덮어쓴다). 알림은 [normalizeReminders] 로 맞춘다.
  Future<void> saveEvent(ScheduleEvent e);
  Future<void> trashEvent(String id);
  Future<void> restoreEvent(String id);

  /// 휴지통의 일정, 최근에 지운 것부터. 반복 일정은 시리즈 하나.
  Future<List<ScheduleEvent>> trashed();

  /// 휴지통의 일정을 완전히 지운다.
  Future<void> deletePermanently(String id);

  /// 휴지통에 든 지 30일이 지난 일정을 완전히 지운다. 지운 수. 앱 화면(메인 엔진)에서만 부른다.
  Future<int> purgeTrash();

  /// 분류를 만들거나 고친다.
  Future<void> saveCategory(EventCategory c);

  /// 분류를 지우고 그 일정은 기본 분류로 옮긴다. 기본 분류면 [StateError].
  Future<void> deleteCategory(String id);

  /// [c] 와 시간이 겹치는 회차 — 저장 전 안내(막지 않는다). 종일 일정은 겹침으로 치지 않는다.
  /// 숨긴 분류도 본다(보이지 않아도 그 시간은 차 있다). [exceptId] 일정은 뺀다.
  Future<List<Occurrence>> overlapping(EventContent c, {String? exceptId});

  /// 미리 알림 예약을 다시 맞춘다. 아직 하는 일이 없다.
  Future<void> syncReminders();
}

@LazySingleton(as: ScheduleUseCase)
class DefaultScheduleUseCase implements ScheduleUseCase {
  DefaultScheduleUseCase(this._repository, this._clock);

  final ScheduleRepository _repository;
  final Clock _clock;

  @override
  Stream<void> get changes => _repository.changes;

  @override
  Future<List<Occurrence>> occurrences(DateTime from, DateTime to) async {
    final all = await _expand(from, to);
    final categories = {
      for (final c in await _repository.categories()) c.id: c,
    };
    return [
      for (final o in all)
        if (categories.of(o.content.categoryId).visible) o,
    ];
  }

  @override
  Future<bool> hasAnyEvent() async => (await _repository.events()).isNotEmpty;

  @override
  Future<List<EventCategory>> categories() => _repository.categories();

  @override
  Future<ScheduleEvent?> event(String id) => _repository.event(id);

  @override
  Future<Occurrence?> occurrence(String eventId, DateTime day) async {
    final e = await _repository.event(eventId);
    if (e == null) return null;
    final exceptions = await _repository.exceptions();
    return occurrenceOn(e, exceptions[eventId] ?? const [], day);
  }

  @override
  Future<void> saveEvent(ScheduleEvent e) => _repository.save(
    e.copyWith(
      content: e.content.copyWith(
        reminders: normalizeReminders(e.content.reminders),
      ),
    ),
  );

  @override
  Future<void> trashEvent(String id) => _repository.trash(id);

  @override
  Future<void> restoreEvent(String id) => _repository.restore(id);

  @override
  Future<List<ScheduleEvent>> trashed() async =>
      (await _repository.events(deleted: true))
        ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));

  @override
  Future<void> deletePermanently(String id) =>
      _repository.deletePermanently(id);

  @override
  Future<int> purgeTrash() => _repository.purgeTrash(_clock.now());

  @override
  Future<void> saveCategory(EventCategory c) async {
    await _repository.saveCategory(c);
    await _resync();
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
    await _resync();
  }

  /// 저장은 됐으니 맞추지 못해도 던지지 않는다 — 다음 [syncReminders] 가 다시 맞춘다.
  Future<void> _resync() async {
    try {
      await syncReminders();
    } on Object catch (e, s) {
      log('sync reminders failed', name: 'schedule', error: e, stackTrace: s);
    }
  }

  @override
  Future<List<Occurrence>> overlapping(
    EventContent c, {
    String? exceptId,
  }) async {
    if (c.allDay) return const [];
    final from = dayOf(c.start);
    final last = dayOf(c.end);
    final limit = DateTime(from.year, from.month, from.day + maxExpandDays);
    final to = DateTime(last.year, last.month, last.day + 1);
    return [
      for (final o in await _expand(from, to.isAfter(limit) ? limit : to))
        if (o.eventId != exceptId && _sameTime(c, o.content)) o,
    ];
  }

  @override
  Future<void> syncReminders() async {}

  Future<List<Occurrence>> _expand(DateTime from, DateTime to) async =>
      occurrencesIn(
        await _repository.events(),
        await _repository.exceptions(),
        from,
        to,
      );
}

/// 시각 있는 두 일정이 같은 시간을 쓰는지. 맞닿기만 한 것은 아니고, 시작 = 끝인 일정은 그 시각
/// 하나를 쓰는 것으로 본다.
bool _sameTime(EventContent a, EventContent b) {
  if (a.allDay || b.allDay) return false;
  if (a.start == b.start) return true;
  return a.start.isBefore(b.end) && b.start.isBefore(a.end);
}
