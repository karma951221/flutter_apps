import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/event/entity/event_draft.dart';
import 'package:modak/presentation/event/cubit/event_form_cubit.dart';
import 'package:modak/presentation/event/page/event_new_page.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockEventUseCase events;
  late List<String> created;

  setUpAll(
    () => registerFallbackValue(
      EventDraft(title: 'x', startsAt: DateTime(2026), place: 'x'),
    ),
  );

  setUp(() {
    events = MockEventUseCase();
    created = [];
    // 오늘 아침 — 시간 고르기의 첫 값(한 시간 뒤 정각)이 10분 규칙을 넘는다.
    final now = DateTime.now();
    final clock = FixedClock(DateTime(now.year, now.month, now.day, 8));
    getIt.registerFactoryParam<EventFormCubit, String, dynamic>(
      (id, _) => EventFormCubit(events, clock, id),
    );
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester tester) =>
      pumpApp(tester, EventNewPage(groupId: 'g1', onCreated: created.add));

  AppButton submit(WidgetTester tester) =>
      tester.widget<AppButton>(find.byKey(const Key('event-submit')));

  Future<void> pickDayAndTime(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('event-day')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-time')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
  }

  testWidgets('날짜 · 시간을 고르기 전엔 불 지피기가 막혀 있다', (tester) async {
    await pump(tester);

    expect(submit(tester).onPressed, isNull);
    await pickDayAndTime(tester);
    expect(submit(tester).onPressed, isNotNull);
  });

  testWidgets('어긋난 칸 아래에 알리고, 고치면 만든 뒤 onCreated', (tester) async {
    when(
      () => events.create(any(), any()),
    ).thenAnswer((_) async => const Ok('e9'));
    await pump(tester);
    await pickDayAndTime(tester);

    await tester.tap(find.byKey(const Key('event-submit')));
    await tester.pumpAndSettle();
    final titleField = tester.widget<TextField>(
      find.byKey(const Key('event-title')),
    );
    expect(titleField.decoration?.errorText, isNotNull);
    verifyNever(() => events.create(any(), any()));

    await tester.enterText(find.byKey(const Key('event-title')), '한강 러닝');
    await tester.scrollUntilVisible(
      find.byKey(const Key('event-place')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('event-place')), '망원');
    await tester.tap(find.byKey(const Key('event-submit')));
    await tester.pumpAndSettle();

    expect(created, ['e9']);
  });

  // 테마 TextButton 이 폭을 꽉 채워서 날짜 · 시간 고르기의 취소 · 확인이 세로로
  // 쌓였다(2026-11-22 에뮬레이터 스모크).
  testWidgets('날짜 · 시간 고르기의 취소 · 확인은 한 줄에 놓인다', (tester) async {
    await pump(tester);

    void expectOneRow() {
      final cancel = tester.getRect(find.text('취소'));
      final ok = tester.getRect(find.text('확인'));
      expect(cancel.center.dy, closeTo(ok.center.dy, 1));
      expect(cancel.right, lessThan(ok.left));
    }

    await tester.tap(find.byKey(const Key('event-day')));
    await tester.pumpAndSettle();
    expectOneRow();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('event-time')));
    await tester.pumpAndSettle();
    expectOneRow();
  });
}
