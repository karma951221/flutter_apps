import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/domain/chat/tool/todo_form_tools.dart';
import 'package:walk/domain/schedule/usecase/todo_use_case.dart';
import 'package:walk/presentation/schedule/cubit/todo_cubit.dart';
import 'package:walk/presentation/schedule/cubit/todo_state.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/schedule_fakes.dart' show SeqIds;
import '../../../support/ai_fill_fakes.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/todo_fakes.dart';

void main() {
  late FakeTodoRepository repo;
  late FakeTodoFiller filler;
  late MutableClock clock;
  late TodoCubit cubit;

  setUp(() {
    repo = FakeTodoRepository();
    filler = FakeTodoFiller();
    clock = MutableClock(DateTime(2026, 12, 6, 9));
    cubit = TodoCubit(
      TodoUseCase(repo, SeqIds(), clock),
      filler,
      const TodoFormTools(),
      clock,
    );
  });

  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  test('shown 은 오늘을 다시 보고 읽는다 — 자정을 넘기면 묶음이 바뀐다', () async {
    await repo.save(todoItem('a', due: DateTime(2026, 12, 6)));
    await cubit.shown();
    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.groups[TodoGroup.today]!.single.id, 'a');

    clock.value = DateTime(2026, 12, 7, 0, 5);
    await cubit.shown();
    expect(cubit.state.groups[TodoGroup.overdue]!.single.id, 'a');
  });

  test('다른 곳이 쓰면 다시 읽는다', () async {
    await cubit.shown();
    await repo.save(todoItem('a'));
    await pumpEventQueue();
    expect(cubit.state.items.single.id, 'a');
  });

  test('읽기 실패 — failed', () async {
    repo.readFailure = StateError('db');
    await cubit.shown();
    expect(cubit.state.failed, isTrue);
    expect(cubit.state.loaded, isFalse);
  });

  group('submit', () {
    test('AI 를 쓸 수 없으면 적은 그대로 넣는다', () async {
      final outcome = await cubit.submit('우유 사기');
      expect(outcome, const TodoSubmitOutcome.added());
      expect(repo.stored.values.single.title, '우유 사기');
      expect(filler.parsed, isEmpty);
    });

    test('AI 가 나누면 drafts — 아직 쓰지 않는다', () async {
      filler
        ..available = const AiFillAvailability.ready(ChatVendor.anthropic)
        ..items = ([TodoDraft(title: '우유 사기'), TodoDraft(title: '계란 사기')]);
      final outcome = await cubit.submit('장보기 우유 계란');
      expect(
        outcome,
        const TodoSubmitOutcome.drafts([
          TodoDraft(title: '우유 사기'),
          TodoDraft(title: '계란 사기'),
        ]),
      );
      expect(repo.stored, isEmpty);
    });

    test('AI 가 실패하면 적은 그대로 넣고 fallbackAdded', () async {
      filler.available = const AiFillAvailability.ready(ChatVendor.openai);
      final outcome = await cubit.submit('보고서');
      expect(outcome, const TodoSubmitOutcome.fallbackAdded());
      expect(repo.stored.values.single.title, '보고서');
    });

    test('동의가 필요하면 needsConsent — 쓰지 않는다', () async {
      filler.available = const AiFillAvailability.needsConsent(
        ChatVendor.anthropic,
      );
      expect(
        await cubit.submit('보고서'),
        const TodoSubmitOutcome.needsConsent(ChatVendor.anthropic),
      );
      expect(repo.stored, isEmpty);
      expect(cubit.state.submitting, isFalse);
    });

    test('진행 중에는 두 번째 보내기를 무시한다 · 빈 글도 무시', () async {
      filler
        ..available = const AiFillAvailability.ready(ChatVendor.anthropic)
        ..gate = Completer<void>();
      final first = cubit.submit('보고서');
      await pumpEventQueue();
      expect(cubit.state.submitting, isTrue);
      expect(await cubit.submit('보고서'), isNull);
      filler.gate!.complete();
      await first;
      expect(filler.parsed, ['보고서']);
      expect(await cubit.submit('   '), isNull);
    });
  });

  test('reorder 는 먼저 보이는 순서를 바꾸고 저장한다', () async {
    await repo.save(todoItem('a', sort: 0));
    await repo.save(todoItem('b', sort: 1));
    await cubit.shown();
    final done = cubit.reorder(['b', 'a']);
    expect(cubit.state.items.map((t) => t.id), ['b', 'a']);
    await done;
    expect(repo.stored['b']!.sort, 0);
  });

  test('delete 는 바로 빼고 지운 것을 준다, restore 로 되돌린다', () async {
    await repo.save(todoItem('a'));
    await cubit.shown();
    final removed = await cubit.delete('a');
    expect(cubit.state.items, isEmpty);
    expect(await cubit.restore(removed!), isTrue);
    await pumpEventQueue();
    expect(cubit.state.items.single.id, 'a');
  });

  group('진짜 AiFiller 로', () {
    Future<(TodoCubit, ScriptedFillModel)> realCubit(
      Map<String, Object?>? input,
    ) async {
      final model = ScriptedFillModel(TodoFormTools.toolName, input);
      final settings = FakeChatSettings('sk-ant-test')
        ..consentedVendor = ChatVendor.anthropic;
      final real = TodoCubit(
        TodoUseCase(repo, SeqIds(), clock),
        fakeAiFiller(
          model: model,
          settings: settings,
          fill: FakeAiFillSettings(),
          clock: clock,
        ),
        const TodoFormTools(),
        clock,
      );
      addTearDown(real.close);
      return (real, model);
    }

    test('fill_todo_form 을 부르면 항목으로 나눈다(아직 쓰지 않음)', () async {
      final (real, model) = await realCubit({
        'items': [
          {'title': '우유 사기'},
          {'title': '보고서', 'due_date': '2026-12-07'},
        ],
      });
      final outcome = await real.submit('우유랑 내일 보고서');
      expect(
        outcome,
        TodoSubmitOutcome.drafts([
          const TodoDraft(title: '우유 사기'),
          TodoDraft(title: '보고서', due: DateTime(2026, 12, 7)),
        ]),
      );
      expect(repo.stored, isEmpty);
      expect(model.requests.single.tools.single.name, 'fill_todo_form');
    });

    test('연결이 끊기면 적은 그대로 넣는다', () async {
      final (real, _) = await realCubit(null);
      final outcome = await real.submit('우유 사기');
      expect(outcome, const TodoSubmitOutcome.fallbackAdded());
      expect(repo.stored.values.single.title, '우유 사기');
    });
  });
}
