import 'package:drift/drift.dart';

import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import 'schedule_database.dart';

/// 시각 글이 깨졌으면 [FormatException].
TodoItem todoFromRow(TodoRow r) => TodoItem(
  id: r.id,
  title: r.title,
  note: r.note,
  due: switch (r.due) {
    final d? => dayOf(parseWallClock(d)),
    null => null,
  },
  doneAt: switch (r.doneAt) {
    final d? => parseWallClock(d),
    null => null,
  },
  sort: r.sort,
  createdAt: parseWallClock(r.createdAt),
  updatedAt: parseWallClock(r.updatedAt),
);

TodosCompanion todoToCompanion(TodoItem t) => TodosCompanion(
  id: Value(t.id),
  title: Value(t.title),
  note: Value(t.note),
  due: Value(switch (t.due) {
    final d? => formatWallDate(d),
    null => null,
  }),
  doneAt: Value(switch (t.doneAt) {
    final d? => formatWallClock(d),
    null => null,
  }),
  sort: Value(t.sort),
  createdAt: Value(formatWallClock(t.createdAt)),
  updatedAt: Value(formatWallClock(t.updatedAt)),
);
