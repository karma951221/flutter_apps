import 'dart:async';

import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/domain/schedule/repository/todo_repository.dart';

/// 메모리 할 일 저장소. 쓰기마다 한 번 알린다.
class FakeTodoRepository implements TodoRepository {
  final stored = <String, TodoItem>{};
  final _changes = StreamController<void>.broadcast();

  /// 두면 읽기가 던진다.
  Object? readFailure;

  void notify() => _changes.add(null);

  Future<void> close() => _changes.close();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<TodoItem>> todos() async {
    if (readFailure case final f?) throw f;
    return stored.values.toList()..sort((a, b) {
      final d = a.sort.compareTo(b.sort);
      return d != 0 ? d : a.id.compareTo(b.id);
    });
  }

  @override
  Future<void> save(TodoItem t) async {
    stored[t.id] = t;
    notify();
  }

  @override
  Future<void> saveAll(List<TodoItem> items) async {
    if (items.isEmpty) return;
    for (final t in items) {
      stored[t.id] = t;
    }
    notify();
  }

  @override
  Future<void> delete(String id) async {
    if (stored.remove(id) != null) notify();
  }

  @override
  Future<int> deleteDone() async {
    final done = [
      for (final t in stored.values)
        if (t.done) t.id,
    ];
    done.forEach(stored.remove);
    if (done.isNotEmpty) notify();
    return done.length;
  }
}

TodoItem todoItem(
  String id, {
  String title = '할 일',
  String note = '',
  DateTime? due,
  DateTime? doneAt,
  int sort = 0,
  DateTime? updatedAt,
}) => TodoItem(
  id: id,
  title: title,
  note: note,
  due: due,
  doneAt: doneAt,
  sort: sort,
  createdAt: DateTime(2026, 12, 1),
  updatedAt: updatedAt ?? DateTime(2026, 12, 1),
);
