import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/chat/tool/todo_form_tools.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/schedule/ai_action/todo_actions.dart';
import 'package:walk/domain/schedule/usecase/todo_use_case.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/schedule_fakes.dart' show SeqIds;
import '../../../support/todo_fakes.dart';

void main() {
  late FakeTodoRepository repo;
  late TodoActions actions;

  setUp(() {
    repo = FakeTodoRepository();
    actions = TodoActions(
      TodoUseCase(repo, SeqIds(), MutableClock(DateTime(2026, 12, 18, 9))),
      const TodoFormTools(),
    );
  });

  tearDown(() => repo.close());

  Future<AiActionOutcome> run(String name, Map<String, Object?> input) =>
      actions.actions.firstWhere((a) => a.name == name).perform(input);

  void seed() {
    repo.stored['a'] = todoItem('a', title: '우유 사기', sort: 0);
    repo.stored['b'] = todoItem('b', title: '세탁소', sort: 1);
    repo.stored['c'] = todoItem(
      'c',
      title: '택배 반품',
      sort: 2,
      doneAt: DateTime(2026, 12, 17),
    );
  }

  test('도구 이름은 todo_ 접두사 · 진행 줄 종류는 appAction', () {
    expect(actions.actions.map((a) => a.name), [
      'todo_list',
      'todo_create',
      'todo_update',
      'todo_delete',
    ]);
    for (final a in actions.actions) {
      expect(chatToolKindOf(a.name), ChatToolKind.appAction);
    }
  });

  test('todo_list 는 기본으로 끝내지 않은 것만, include_done 이면 모두', () async {
    seed();
    final open = (await run('todo_list', {})) as AiActionDone;
    expect((open.echo['todos']! as List).map((t) => (t as Map)['todo_id']), [
      'a',
      'b',
    ]);
    final all =
        (await run('todo_list', {'include_done': true})) as AiActionDone;
    expect(all.echo['todos'], hasLength(3));
    final found = (await run('todo_list', {'query': '세탁'})) as AiActionDone;
    expect(found.echo['todos'], hasLength(1));
  });

  test('todo_create 는 바로 넣고, 되돌리면 넣은 것만 지운다', () async {
    seed();
    final out = await run('todo_create', {
      'items': [
        {'title': '장보기', 'due_date': '2026-12-19'},
        {'title': '설거지'},
      ],
    });
    final receipt = (out as AiActionDone).receipt!;
    expect(receipt.count, 2);
    expect(receipt.title, '장보기');
    expect(receipt.when, DateTime(2026, 12, 19));
    expect(repo.stored, hasLength(5));

    expect(await receipt.undo!(), isTrue);
    expect(repo.stored.keys, unorderedEquals(['a', 'b', 'c']));
  });

  test('todo_update done 참이면 끝냄 카드 · 되돌리면 그대로', () async {
    seed();
    final out = await run('todo_update', {'todo_id': 'a', 'done': true});
    final receipt = (out as AiActionDone).receipt!;
    expect(receipt.verb, AiActionVerb.completed);
    expect(repo.stored['a']!.done, isTrue);

    expect(await receipt.undo!(), isTrue);
    expect(repo.stored['a'], todoItem('a', title: '우유 사기', sort: 0));
  });

  test('todo_update 는 마감을 빈 글로 지우고, 바뀐 것이 없으면 거절', () async {
    repo.stored['a'] = todoItem('a', title: '우유', due: DateTime(2026, 12, 20));
    final out = await run('todo_update', {'todo_id': 'a', 'due_date': ''});
    expect((out as AiActionDone).receipt!.verb, AiActionVerb.updated);
    expect(repo.stored['a']!.due, isNull);
    expect(
      await run('todo_update', {'todo_id': 'a', 'title': '우유'}),
      const AiActionOutcome.rejected('no_change'),
    );
    expect(
      await run('todo_update', {'todo_id': 'zz', 'done': true}),
      const AiActionOutcome.rejected('not_found'),
    );
  });

  test('todo_delete 는 확인을 먼저 받고, 확인하면 지우고 되돌리면 넣는다', () async {
    seed();
    final out = await run('todo_delete', {
      'todo_ids': ['a', 'c', 'nope'],
    });
    final confirm = out as AiActionNeedsConfirm;
    expect(confirm.preview.count, 2);
    expect(confirm.preview.titles, ['우유 사기', '택배 반품']);
    expect(repo.stored, hasLength(3));

    final receipt = ((await confirm.apply()) as AiActionDone).receipt!;
    expect(receipt.count, 2);
    expect(repo.stored.keys, ['b']);
    expect(await receipt.undo!(), isTrue);
    expect(repo.stored, hasLength(3));
  });

  test('todo_delete 에 아는 id 가 없으면 not_found', () async {
    expect(
      await run('todo_delete', {
        'todo_ids': ['x'],
      }),
      const AiActionOutcome.rejected('not_found'),
    );
  });
}
