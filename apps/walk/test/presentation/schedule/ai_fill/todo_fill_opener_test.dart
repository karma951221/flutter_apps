import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/tool/todo_form_tools.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/presentation/ai_fill/ai_fill_chip.dart';
import 'package:walk/presentation/ai_fill/ai_fill_openers.dart';
import 'package:walk/presentation/chat/cubit/chat_state.dart';
import 'package:walk/presentation/schedule/ai_fill/todo_fill_opener.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/todo_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  late FakeTodoRepository repo;

  setUp(() {
    final clock = MutableClock(DateTime(2026, 12, 6, 9));
    getIt.registerSingleton<Clock>(clock);
    repo = registerFakeTodos(clock);
  });

  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  final draft = TodoFillDraft([
    const TodoDraft(title: '우유 사기'),
    TodoDraft(title: '보고서', due: DateTime(2026, 12, 7)),
  ]);

  Future<List<String>> pumpChip(WidgetTester tester, ChatFormFill form) async {
    final saved = <String>[];
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AiFillChip(
          form: form,
          onOpen: () => openChatFormFill(context, form, onSaved: saved.add),
        ),
      ),
      size: const Size(400, 800),
    );
    return saved;
  }

  test('등록돼 있고 할 일 초안만 받는다', () {
    expect(aiFillOpenerOf(draft), isA<TodoFillOpener>());
  });

  testWidgets('칩을 누르면 확인 시트, 넣으면 저장하고 onSaved · 스낵바', (tester) async {
    final saved = await pumpChip(
      tester,
      ChatFormFill(callId: 't1', draft: draft),
    );
    expect(find.text('할 일 2개 확인'), findsOneWidget);

    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('todo-confirm-add')));
    await tester.pumpAndSettle();

    expect(saved, ['t1']);
    expect(
      repo.stored.values.map((t) => t.title),
      containsAll(['우유 사기', '보고서']),
    );
    expect(find.text('할 일 2개를 넣었어요'), findsOneWidget);
  });

  testWidgets('시트를 닫으면 아무것도 넣지 않는다', (tester) async {
    final saved = await pumpChip(
      tester,
      ChatFormFill(callId: 't1', draft: draft),
    );
    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(repo.stored, isEmpty);
  });

  testWidgets('넣은 칩은 "넣음" 으로 누를 수 없다', (tester) async {
    await pumpChip(
      tester,
      ChatFormFill(callId: 't1', draft: draft, saved: true),
    );
    expect(find.text('넣음 — 할 일 2개'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
  });
}
