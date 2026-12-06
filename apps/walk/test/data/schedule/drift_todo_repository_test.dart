import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/schedule/database/schedule_database.dart';
import 'package:walk/data/schedule/drift_todo_repository.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';

TodoItem todo(
  String id, {
  int sort = 0,
  DateTime? due,
  DateTime? doneAt,
  String title = '보고서',
}) => TodoItem(
  id: id,
  title: title,
  note: '메모',
  due: due,
  doneAt: doneAt,
  sort: sort,
  createdAt: DateTime(2026, 12, 6, 9),
  updatedAt: DateTime(2026, 12, 6, 9, 30),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ScheduleDatabase db;
  late DriftTodoRepository repo;
  late int notified;

  setUp(() {
    db = ScheduleDatabase(NativeDatabase.memory());
    repo = DriftTodoRepository(db);
    notified = 0;
    repo.changes.listen((_) => notified++);
  });

  tearDown(() async {
    repo.dispose();
    await db.close();
  });

  test('저장하고 읽으면 같은 값 — 마감 · 완료 있음/없음', () async {
    final a = todo('a', due: DateTime(2026, 12, 7));
    final b = todo('b', sort: 1, doneAt: DateTime(2026, 12, 6, 10, 5));
    await repo.save(a);
    await repo.save(b);

    expect(await repo.todos(), [a, b]);
  });

  test('순서값 오름차순으로 읽는다', () async {
    await repo.save(todo('a', sort: 3));
    await repo.save(todo('b', sort: 1));
    await repo.save(todo('c', sort: 2));

    expect((await repo.todos()).map((t) => t.id), ['b', 'c', 'a']);
  });

  test('saveAll 은 한 번만 알린다', () async {
    await repo.saveAll([todo('a'), todo('b', sort: 1)]);
    await Future<void>.delayed(Duration.zero);

    expect(notified, 1);
    expect(await repo.todos(), hasLength(2));
  });

  test('덮어쓴다', () async {
    await repo.save(todo('a'));
    await repo.save(todo('a', title: '고친 제목'));

    expect((await repo.todos()).single.title, '고친 제목');
  });

  test('delete — 없는 id 면 알리지 않는다', () async {
    await repo.save(todo('a'));
    await repo.delete('a');
    await repo.delete('none');
    await Future<void>.delayed(Duration.zero);

    expect(await repo.todos(), isEmpty);
    expect(notified, 2);
  });

  test('deleteDone 은 끝낸 것만 지운다', () async {
    await repo.save(todo('a'));
    await repo.save(todo('b', doneAt: DateTime(2026, 12, 6, 11)));

    expect(await repo.deleteDone(), 1);
    expect((await repo.todos()).map((t) => t.id), ['a']);
  });

  test('시각 글이 깨진 행은 건너뛴다', () async {
    await repo.save(todo('a'));
    await db.customStatement(
      'INSERT INTO todos (id, title, note, sort, created_at, updated_at) '
      "VALUES ('bad', 'x', '', 1, 'broken', 'broken')",
    );

    expect((await repo.todos()).map((t) => t.id), ['a']);
  });
}
