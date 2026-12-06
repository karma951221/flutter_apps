import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/presentation/chat/cubit/chat_state.dart';
import 'package:walk/presentation/chat/widget/todo_form_chip.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/todo_fakes.dart';
import '../../schedule/schedule_test_app.dart';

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

  final form = ChatTodoForm(
    callId: 't1',
    drafts: [
      const TodoDraft(title: '우유 사기'),
      TodoDraft(title: '보고서', due: DateTime(2026, 12, 7)),
    ],
  );

  Future<List<String>> pumpChip(WidgetTester tester, ChatTodoForm f) async {
    final saved = <String>[];
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => TodoFormChip(
          form: f,
          onOpen: () => openChatTodoForm(context, f, onSaved: saved.add),
        ),
      ),
      size: const Size(400, 800),
    );
    return saved;
  }

  testWidgets('누르면 확인 시트, 넣으면 저장하고 onSaved', (tester) async {
    final saved = await pumpChip(tester, form);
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

  testWidgets('닫으면 아무것도 넣지 않는다', (tester) async {
    final saved = await pumpChip(tester, form);
    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(repo.stored, isEmpty);
  });

  testWidgets('넣은 칩은 누를 수 없다', (tester) async {
    await pumpChip(tester, form.copyWith(saved: true));
    expect(find.text('넣음 — 할 일 2개'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
  });
}
