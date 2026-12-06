import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/domain/schedule/usecase/todo_use_case.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/schedule_fakes.dart' show SeqIds;
import '../../../support/todo_fakes.dart';

void main() {
  group('groupTodos', () {
    final today = DateTime(2026, 12, 6);
    final items = [
      todoItem('past', due: DateTime(2026, 12, 5), sort: 5),
      todoItem('past-old', due: DateTime(2026, 11, 30), sort: 9),
      todoItem('today-b', due: DateTime(2026, 12, 6), sort: 2),
      todoItem('today-a', due: DateTime(2026, 12, 6), sort: 1),
      todoItem('next', due: DateTime(2026, 12, 7), sort: 0),
      todoItem('later', due: DateTime(2026, 12, 20), sort: -1),
      todoItem('none', sort: 3),
      todoItem('done-old', doneAt: DateTime(2026, 12, 1, 9)),
      todoItem(
        'done-new',
        due: DateTime(2026, 12, 1),
        doneAt: DateTime(2026, 12, 5),
      ),
    ];

    List<String> ids(Map<TodoGroup, List<TodoItem>> g, TodoGroup k) => [
      for (final t in g[k]!) t.id,
    ];

    test('지난 · 오늘 · 앞으로 · 날짜 없음 · 완료로 나누고 묶음마다 정렬한다', () {
      final g = groupTodos(items, today);
      expect(ids(g, TodoGroup.overdue), ['past-old', 'past']);
      expect(ids(g, TodoGroup.today), ['today-a', 'today-b']);
      expect(ids(g, TodoGroup.upcoming), ['next', 'later']);
      expect(ids(g, TodoGroup.someday), ['none']);
      expect(ids(g, TodoGroup.done), ['done-new', 'done-old']);
    });

    test('빈 묶음도 키가 있다', () {
      final g = groupTodos(const [], today);
      expect(g.keys, TodoGroup.values);
      expect(g.values.every((l) => l.isEmpty), isTrue);
    });

    test('자정을 넘기면 오늘이던 것이 지난 마감으로', () {
      final g = groupTodos(items, DateTime(2026, 12, 7));
      expect(ids(g, TodoGroup.overdue), [
        'past-old',
        'past',
        'today-a',
        'today-b',
      ]);
      expect(ids(g, TodoGroup.today), ['next']);
    });
  });

  group('TodoUseCase', () {
    late FakeTodoRepository repo;
    late MutableClock clock;
    late TodoUseCase useCase;

    setUp(() {
      repo = FakeTodoRepository();
      clock = MutableClock(DateTime(2026, 12, 6, 9));
      useCase = TodoUseCase(repo, SeqIds(), clock);
    });

    test('addDrafts — 빈 제목은 버리고 다듬어 목록 끝에 붙인다', () async {
      await repo.save(todoItem('old', sort: 7));
      final n = await useCase.addDrafts([
        TodoDraft(title: '  보고서  ', due: DateTime(2026, 12, 7, 15)),
        const TodoDraft(title: '   '),
        const TodoDraft(title: '우유', note: ' 2개 '),
      ]);

      expect(n, 2);
      final all = await useCase.todos();
      expect(all.map((t) => (t.title, t.sort)), [
        ('할 일', 7),
        ('보고서', 8),
        ('우유', 9),
      ]);
      expect(all[1].due, DateTime(2026, 12, 7));
      expect(all[2].note, '2개');
      expect(all[1].createdAt, DateTime(2026, 12, 6, 9));
    });

    test('addText — 100자를 넘으면 나머지는 메모로', () async {
      await useCase.addText('${'가' * 100}나');
      final t = (await useCase.todos()).single;
      expect(t.title, '가' * 100);
      expect(t.note, '나');
    });

    test('setDone — 끝내면 시각, 되살리면 목록 끝으로', () async {
      await repo.save(todoItem('a', sort: 0));
      await repo.save(todoItem('b', sort: 1));
      await useCase.setDone('a', true);
      expect(repo.stored['a']!.doneAt, DateTime(2026, 12, 6, 9));

      await useCase.setDone('a', false);
      expect(repo.stored['a']!.doneAt, isNull);
      expect(repo.stored['a']!.sort, 2);
    });

    test('delete → restore 는 같은 항목', () async {
      final a = todoItem('a', title: '보고서', sort: 3);
      await repo.save(a);
      final removed = await useCase.delete('a');
      expect(await useCase.todos(), isEmpty);
      await useCase.restore(removed!);
      expect(await useCase.todos(), [a]);
      expect(await useCase.delete('none'), isNull);
    });

    test('reorder — 그 항목들의 순서값을 나눠 갖고 다른 것은 그대로', () async {
      await repo.save(todoItem('a', sort: 1));
      await repo.save(todoItem('x', sort: 2));
      await repo.save(todoItem('b', sort: 3));
      await repo.save(todoItem('c', sort: 5));

      await useCase.reorder(['c', 'a', 'b']);

      expect(repo.stored['c']!.sort, 1);
      expect(repo.stored['a']!.sort, 3);
      expect(repo.stored['b']!.sort, 5);
      expect(repo.stored['x']!.sort, 2);
    });

    test('update — 빈 제목이면 저장하지 않는다, 아니면 고친 시각', () async {
      final a = todoItem('a', title: '원래');
      await repo.save(a);
      clock.value = DateTime(2026, 12, 6, 10);
      await useCase.update(a.copyWith(title: '  '));
      expect(repo.stored['a']!.title, '원래');
      await useCase.update(a.copyWith(title: '바꿈'));
      expect(repo.stored['a']!.title, '바꿈');
      expect(repo.stored['a']!.updatedAt, DateTime(2026, 12, 6, 10));
    });

    test('clearDone 은 끝낸 것만', () async {
      await repo.save(todoItem('a'));
      await repo.save(todoItem('b', doneAt: DateTime(2026, 12, 5)));
      expect(await useCase.clearDone(), 1);
      expect(repo.stored.keys, ['a']);
    });
  });
}
