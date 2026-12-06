import 'dart:async';
import 'dart:developer';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../domain/schedule/entity/todo_item.dart';
import '../../domain/schedule/repository/todo_repository.dart';
import 'database/schedule_database.dart';
import 'database/todo_mapper.dart';

/// getIt.reset · 테스트 해제 때 `changes` 를 닫는다.
void disposeTodoRepository(TodoRepository r) =>
    (r as DriftTodoRepository).dispose();

/// 일정 DB 의 `todos` 표.
@LazySingleton(as: TodoRepository, dispose: disposeTodoRepository)
class DriftTodoRepository implements TodoRepository {
  DriftTodoRepository(this._db);

  final ScheduleDatabase _db;
  final _changes = StreamController<void>.broadcast();

  void dispose() => unawaited(_changes.close());

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<TodoItem>> todos() async {
    final q = _db.select(_db.todos)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sort),
        (t) => OrderingTerm.asc(t.id),
      ]);
    final result = <TodoItem>[];
    for (final r in await q.get()) {
      try {
        result.add(todoFromRow(r));
      } on FormatException {
        // 내용은 적지 않는다 — 로그에 할 일 글이 남지 않게.
        log('unreadable todo row: ${r.id}', name: 'schedule');
      }
    }
    return result;
  }

  @override
  Future<void> save(TodoItem t) async {
    await _db.into(_db.todos).insertOnConflictUpdate(todoToCompanion(t));
    _notify();
  }

  @override
  Future<void> saveAll(List<TodoItem> items) async {
    if (items.isEmpty) return;
    await _db.batch(
      (b) => b.insertAllOnConflictUpdate(_db.todos, [
        for (final t in items) todoToCompanion(t),
      ]),
    );
    _notify();
  }

  @override
  Future<void> delete(String id) async {
    final n = await (_db.delete(_db.todos)..where((t) => t.id.equals(id))).go();
    if (n > 0) _notify();
  }

  @override
  Future<int> deleteDone() async {
    final n = await (_db.delete(
      _db.todos,
    )..where((t) => t.doneAt.isNotNull())).go();
    if (n > 0) _notify();
    return n;
  }
}
