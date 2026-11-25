import 'dart:async';
import 'dart:developer';

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../domain/schedule/entity/event_category.dart';
import '../../domain/schedule/entity/event_exception.dart';
import '../../domain/schedule/entity/schedule_event.dart';
import '../../domain/schedule/entity/schedule_trash.dart';
import '../../domain/schedule/entity/wall_clock.dart';
import '../../domain/schedule/repository/schedule_repository.dart';
import '../../domain/schedule/usecase/series_edit.dart';
import 'database/schedule_database.dart';
import 'database/schedule_mapper.dart';

/// getIt.reset · 테스트 해제 때 `changes` 를 닫는다.
void disposeScheduleRepository(ScheduleRepository r) =>
    (r as DriftScheduleRepository).dispose();

@LazySingleton(as: ScheduleRepository, dispose: disposeScheduleRepository)
class DriftScheduleRepository implements ScheduleRepository {
  DriftScheduleRepository(this._db, this._clock);

  final ScheduleDatabase _db;
  final Clock _clock;
  final _changes = StreamController<void>.broadcast();

  void dispose() => unawaited(_changes.close());

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<ScheduleEvent>> events({bool deleted = false}) async {
    final q = _db.select(_db.events)
      ..where((e) => deleted ? e.deletedAt.isNotNull() : e.deletedAt.isNull())
      ..orderBy([
        (e) => OrderingTerm.asc(e.startAt),
        (e) => OrderingTerm.asc(e.id),
      ]);
    return [
      for (final r in await q.get())
        ?_readable('event', r.id, () => eventFromRow(r)),
    ];
  }

  /// [read] 한 것. 시각 글이 깨진 행이면 null — 한 행 때문에 모든 일정이 안 보이지 않게 건너뛴다.
  ///
  /// 오류에는 그 열의 글이 들어 있어 적지 않는다 — 로그에 일정 내용이 남지 않게.
  static T? _readable<T extends Object>(
    String table,
    String id,
    T Function() read,
  ) {
    try {
      return read();
    } on FormatException {
      log('unreadable $table row: $id', name: 'schedule');
      return null;
    }
  }

  @override
  Future<ScheduleEvent?> event(String id) async {
    final r = await (_db.select(
      _db.events,
    )..where((e) => e.id.equals(id))).getSingleOrNull();
    return r == null ? null : eventFromRow(r);
  }

  @override
  Future<Map<String, List<EventException>>> exceptions() async {
    final rows = await (_db.select(
      _db.exceptions,
    )..orderBy([(x) => OrderingTerm.asc(x.occurrenceDay)])).get();
    final map = <String, List<EventException>>{};
    for (final r in rows) {
      final x = _readable('exception', r.eventId, () => exceptionFromRow(r));
      if (x != null) (map[r.eventId] ??= []).add(x);
    }
    return map;
  }

  @override
  Future<void> save(ScheduleEvent e) async {
    await _db.into(_db.events).insertOnConflictUpdate(eventToCompanion(e));
    _notify();
  }

  @override
  Future<void> putException(EventException x) async {
    await _db
        .into(_db.exceptions)
        .insertOnConflictUpdate(exceptionToCompanion(x));
    _notify();
  }

  @override
  Future<void> removeException(String eventId, DateTime occurrenceDay) async {
    await _deleteException(eventId, occurrenceDay);
    _notify();
  }

  Future<void> _deleteException(String eventId, DateTime occurrenceDay) =>
      (_db.delete(_db.exceptions)..where(
            (x) =>
                x.eventId.equals(eventId) &
                x.occurrenceDay.equals(formatWallDate(occurrenceDay)),
          ))
          .go();

  @override
  Future<SeriesEditResult?> editSeries(
    String id,
    SeriesEditResult? Function(ScheduleEvent, List<EventException>) plan,
  ) async {
    final r = await _db.transaction(() async {
      final series = await event(id);
      if (series == null || series.deletedAt != null) return null;
      final rows =
          await (_db.select(_db.exceptions)
                ..where((x) => x.eventId.equals(id))
                ..orderBy([(x) => OrderingTerm.asc(x.occurrenceDay)]))
              .get();
      final r = plan(series, [for (final row in rows) exceptionFromRow(row)]);
      if (r != null && !r.isEmpty) await _writeSeriesEdit(r);
      return r;
    });
    if (r != null && !r.isEmpty) _notify();
    return r;
  }

  @override
  Future<void> applySeriesEdit(SeriesEditResult r) async {
    await _db.transaction(() => _writeSeriesEdit(r));
    _notify();
  }

  @override
  Future<bool> undo(AppliedSeriesEdit edit) async {
    final ids = {
      edit.before.id,
      for (final e in edit.applied.upsertEvents) e.id,
    };
    final undone = await _db.transaction(() async {
      final events = await (_db.select(
        _db.events,
      )..where((e) => e.id.isIn(ids))).get();
      final exceptions = await (_db.select(
        _db.exceptions,
      )..where((x) => x.eventId.isIn(ids))).get();
      if (!canUndoSeriesEdit(
        edit,
        events: events.map(eventFromRow),
        exceptions: exceptions.map(exceptionFromRow),
      )) {
        return false;
      }
      await _writeSeriesEdit(edit.undo);
      return true;
    });
    if (undone) _notify();
    return undone;
  }

  Future<void> _writeSeriesEdit(SeriesEditResult r) async {
    for (final (eventId, day) in r.removeExceptions) {
      await _deleteException(eventId, day);
    }
    await (_db.delete(
      _db.exceptions,
    )..where((x) => x.eventId.isIn(r.removeEvents))).go();
    await (_db.delete(
      _db.events,
    )..where((e) => e.id.isIn(r.removeEvents))).go();
    for (final e in r.upsertEvents) {
      await _db.into(_db.events).insertOnConflictUpdate(eventToCompanion(e));
    }
    for (final x in r.upsertExceptions) {
      await _db
          .into(_db.exceptions)
          .insertOnConflictUpdate(exceptionToCompanion(x));
    }
  }

  @override
  Future<void> trash(String id) async {
    final rows =
        await (_db.update(
          _db.events,
        )..where((e) => e.id.equals(id) & e.deletedAt.isNull())).write(
          EventsCompanion(deletedAt: Value(formatWallClock(_clock.now()))),
        );
    if (rows > 0) _notify();
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(_db.events)..where((e) => e.id.equals(id))).write(
      const EventsCompanion(deletedAt: Value(null)),
    );
    _notify();
  }

  @override
  Future<void> deletePermanently(String id) async {
    final deleted = await _db.transaction(() async {
      final rows = await (_db.delete(
        _db.events,
      )..where((e) => e.id.equals(id) & e.deletedAt.isNotNull())).go();
      if (rows == 0) return false;
      await (_db.delete(
        _db.exceptions,
      )..where((x) => x.eventId.equals(id))).go();
      return true;
    });
    if (deleted) _notify();
  }

  @override
  Future<int> purgeTrash(DateTime now) async {
    final cutoff = formatWallClock(addWall(now, -kScheduleTrashKeep));
    final count = await _db.transaction(() async {
      final ids =
          await (_db.selectOnly(_db.events)
                ..addColumns([_db.events.id])
                ..where(
                  _db.events.deletedAt.isNotNull() &
                      _db.events.deletedAt.isSmallerThanValue(cutoff),
                ))
              .map((r) => r.read(_db.events.id)!)
              .get();
      if (ids.isEmpty) return 0;
      await (_db.delete(
        _db.exceptions,
      )..where((x) => x.eventId.isIn(ids))).go();
      await (_db.delete(_db.events)..where((e) => e.id.isIn(ids))).go();
      return ids.length;
    });
    if (count > 0) _notify();
    return count;
  }

  @override
  Future<List<EventCategory>> categories() async {
    final rows =
        await (_db.select(_db.categories)..orderBy([
              (c) => OrderingTerm.asc(c.sort),
              (c) => OrderingTerm.asc(c.id),
            ]))
            .get();
    return [for (final r in rows) categoryFromRow(r)];
  }

  @override
  Future<void> saveCategory(EventCategory c) async {
    await _db.transaction(() async {
      final row = await _categoryRow(c.id);
      await _db
          .into(_db.categories)
          .insertOnConflictUpdate(
            categoryToCompanion(c.copyWith(isDefault: row?.isDefault ?? false)),
          );
    });
    _notify();
  }

  Future<CategoryRow?> _categoryRow(String id) => (_db.select(
    _db.categories,
  )..where((c) => c.id.equals(id))).getSingleOrNull();

  @override
  Future<void> deleteCategory(String id) async {
    final row = await _categoryRow(id);
    if (id == kDefaultCategoryId || (row?.isDefault ?? false)) {
      throw StateError('기본 분류는 지울 수 없다');
    }
    await _db.transaction(() async {
      await (_db.update(_db.events)..where((e) => e.categoryId.equals(id)))
          .write(const EventsCompanion(categoryId: Value(kDefaultCategoryId)));
      await (_db.update(
        _db.exceptions,
      )..where((x) => x.categoryId.equals(id))).write(
        const ExceptionsCompanion(categoryId: Value(kDefaultCategoryId)),
      );
      await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
    });
    _notify();
  }
}
