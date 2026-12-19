import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/presentation/schedule/widget/todo_input_bar.dart';
import 'package:walk/presentation/schedule/widget/todo_view.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/todo_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  late MutableClock clock;
  late FakeTodoFiller filler;
  late FakeTodoRepository repo;

  setUp(() {
    clock = MutableClock(DateTime(2026, 12, 6, 9));
    filler = FakeTodoFiller();
    getIt.registerSingleton<Clock>(clock);
    repo = registerFakeTodos(clock, filler: filler);
  });

  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  Future<void> pump(WidgetTester tester) async {
    await pumpScheduleApp(
      tester,
      const TodoView(active: true),
      size: const Size(400, 800),
    );
  }

  Finder send() => find.byKey(const Key('todo-send'));

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('todo-input')), text);
    await tester.pump();
  }

  bool sendEnabled(WidgetTester tester) =>
      tester.widget<IconButton>(send()).onPressed != null;

  testWidgets('비었으면 안내, 공백만 적으면 보내기를 막는다', (tester) async {
    await pump(tester);
    expect(find.text('할 일을 적어 두세요'), findsOneWidget);
    expect(sendEnabled(tester), isFalse);
    await type(tester, '   ');
    expect(sendEnabled(tester), isFalse);
  });

  testWidgets('묶음 머리와 마감 — 비어 있는 묶음은 그리지 않는다', (tester) async {
    repo.stored['a'] = todoItem('a', title: '보고서', due: DateTime(2026, 12, 5));
    repo.stored['b'] = todoItem('b', title: '우유', sort: 1);
    await pump(tester);
    expect(find.text('지난 마감'), findsOneWidget);
    expect(find.text('날짜 없음'), findsOneWidget);
    expect(find.text('앞으로'), findsNothing);
    expect(find.text('보고서'), findsOneWidget);
  });

  testWidgets('체크하면 완료 묶음(접힘)으로, 펼치면 보인다', (tester) async {
    repo.stored['a'] = todoItem('a', title: '보고서');
    await pump(tester);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('완료 1'), findsOneWidget);
    expect(find.text('보고서'), findsNothing);

    await tester.tap(find.byKey(const Key('todo-done-header')));
    await tester.pumpAndSettle();
    expect(find.text('보고서'), findsOneWidget);
    expect(repo.stored['a']!.done, isTrue);
  });

  testWidgets('AI 를 쓸 수 없으면 적은 그대로 넣고 입력을 비운다', (tester) async {
    await pump(tester);
    await type(tester, '우유 사기');
    await tester.tap(send());
    await tester.pumpAndSettle();
    expect(repo.stored.values.single.title, '우유 사기');
    expect(find.text('우유 사기'), findsOneWidget);
    final field = tester.widget<TextField>(find.byKey(const Key('todo-input')));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('AI 정리가 실패하면 그대로 넣고 안내한다', (tester) async {
    filler.available = const AiFillAvailability.ready(ChatVendor.anthropic);
    await pump(tester);
    await type(tester, '보고서');
    await tester.tap(send());
    await tester.pumpAndSettle();
    expect(find.text('AI 정리를 못 해 적은 그대로 넣었어요'), findsOneWidget);
    expect(repo.stored.values.single.title, '보고서');
    // 안내는 입력창을 가리지 않고 그 바로 위에 앉는다.
    final card = tester.getRect(
      find
          .descendant(
            of: find.byType(AppSnackBarCard),
            matching: find.byType(Material),
          )
          .first,
    );
    final input = tester.getRect(find.byType(TodoInputBar));
    expect(card.overlaps(input), isFalse, reason: '$card ∩ $input');
    expect(input.top - card.bottom, lessThanOrEqualTo(AppSpacing.md));
  });

  testWidgets('AI 가 나누면 확인 시트 — 체크를 푼 항목은 빼고 넣는다', (tester) async {
    filler
      ..available = const AiFillAvailability.ready(ChatVendor.anthropic)
      ..items = ([
        TodoDraft(title: '보고서 쓰기', due: DateTime(2026, 12, 7)),
        const TodoDraft(title: '우유 사기'),
        const TodoDraft(title: '계란 사기'),
      ]);
    await pump(tester);
    await type(tester, '내일까지 보고서, 장보기 우유 계란');
    await tester.tap(send());
    await tester.pumpAndSettle();

    expect(find.text('할 일 확인'), findsOneWidget);
    expect(find.text('내일'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('todo-confirm-check-2')));
    await tester.pump();
    expect(find.text('2개 넣기'), findsOneWidget);
    await tester.tap(find.byKey(const Key('todo-confirm-add')));
    await tester.pumpAndSettle();

    final titles = repo.stored.values.map((t) => t.title).toList();
    expect(titles, ['보고서 쓰기', '우유 사기']);
    expect(repo.stored.values.first.due, DateTime(2026, 12, 7));
    final field = tester.widget<TextField>(find.byKey(const Key('todo-input')));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('확인 시트를 닫으면 쓰지 않고 입력이 남는다', (tester) async {
    filler
      ..available = const AiFillAvailability.ready(ChatVendor.anthropic)
      ..items = ([TodoDraft(title: '우유 사기')]);
    await pump(tester);
    await type(tester, '우유');
    await tester.tap(send());
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(repo.stored, isEmpty);
    final field = tester.widget<TextField>(find.byKey(const Key('todo-input')));
    expect(field.controller!.text, '우유');
  });

  testWidgets('공통 AI로 채우기 동의를 물어 켜면 정리한다', (tester) async {
    filler
      ..available = const AiFillAvailability.needsConsent(ChatVendor.anthropic)
      ..items = ([TodoDraft(title: '우유 사기')]);
    await pump(tester);
    await type(tester, '우유');
    await tester.tap(send());
    await tester.pumpAndSettle();
    expect(find.text('AI로 채우기'), findsOneWidget);
    await tester.tap(find.text('켜기'));
    await tester.pumpAndSettle();
    expect(filler.consented, ChatVendor.anthropic);
    expect(find.text('할 일 확인'), findsOneWidget);
  });

  testWidgets('동의에서 안 함이면 끄고 그대로 넣는다', (tester) async {
    filler.available = const AiFillAvailability.needsConsent(ChatVendor.openai);
    await pump(tester);
    await type(tester, '우유');
    await tester.tap(send());
    await tester.pumpAndSettle();
    await tester.tap(find.text('안 함'));
    await tester.pumpAndSettle();
    expect(filler.declined, isTrue);
    expect(repo.stored.values.single.title, '우유');
  });

  testWidgets('정리하는 동안 보내기 대신 진행 표시', (tester) async {
    filler
      ..available = const AiFillAvailability.ready(ChatVendor.anthropic)
      ..gate = Completer<void>();
    await pump(tester);
    await type(tester, '보고서');
    await tester.tap(send());
    await tester.pump();
    expect(send(), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    filler.gate!.complete();
    await tester.pumpAndSettle();
    expect(send(), findsOneWidget);
  });

  testWidgets('누르면 편집 시트 — 제목 · 마감 지우기를 저장한다', (tester) async {
    repo.stored['a'] = todoItem('a', title: '보고서', due: DateTime(2026, 12, 9));
    await pump(tester);
    await tester.tap(find.text('보고서'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('todo-edit-title')), '보고서 쓰기');
    await tester.tap(find.byTooltip('마감 지우기'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('todo-edit-save')));
    await tester.pumpAndSettle();
    expect(repo.stored['a']!.title, '보고서 쓰기');
    expect(repo.stored['a']!.due, isNull);
  });

  testWidgets('편집 시트에서 지우면 되돌리기 스낵바', (tester) async {
    repo.stored['a'] = todoItem('a', title: '보고서');
    await pump(tester);
    await tester.tap(find.text('보고서'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('todo-edit-delete')));
    await tester.pumpAndSettle();
    expect(repo.stored, isEmpty);
    expect(find.text('할 일을 지웠어요'), findsOneWidget);
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(repo.stored.keys, ['a']);
  });

  testWidgets('완료 비우기는 확인 뒤 끝낸 것만 지운다', (tester) async {
    repo.stored['a'] = todoItem('a', title: '남김');
    repo.stored['b'] = todoItem(
      'b',
      title: '끝냄',
      doneAt: DateTime(2026, 12, 5),
    );
    await pump(tester);
    await tester.tap(find.byKey(const Key('todo-done-header')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('todo-clear-done')));
    await tester.pumpAndSettle();
    expect(find.text('완료한 할 일 1개를 지울까요?'), findsOneWidget);
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    expect(repo.stored.keys, ['a']);
  });
}
