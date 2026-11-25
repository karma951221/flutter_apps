import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/usecase/occurrences.dart';
import 'package:walk/presentation/schedule/widget/recurrence_sheet.dart';

import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  RecurrenceChoice? picked;
  var closed = false;
  // 수요일, 넷째 주이자 마지막 주.
  final wed = DateTime(2026, 11, 25, 14);

  Future<void> open(
    WidgetTester tester, {
    DateTime? start,
    Recurrence? current,
    Recurrence? opened,
    int weekStart = DateTime.sunday,
    Locale locale = const Locale('ko'),
    bool dark = false,
    Size size = const Size(400, 1400),
    double textScale = 1,
  }) async {
    picked = null;
    closed = false;
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AppButton.primary(
          label: '열기',
          onPressed: () => unawaited(
            RecurrenceSheet.show(
              context,
              start: start ?? wed,
              current: current,
              opened: opened,
              weekStart: weekStart,
              now: DateTime(2026, 11, 25, 10),
            ).then((v) {
              picked = v;
              closed = true;
            }),
          ),
        ),
      ),
      locale: locale,
      dark: dark,
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Finder key(String k) => find.byKey(Key(k));
  Future<void> tapKey(WidgetTester tester, String k) async {
    await tester.ensureVisible(key(k));
    await tester.tap(key(k));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String k, String text) async {
    await tester.enterText(key(k), text);
    await tester.pumpAndSettle();
  }

  bool canFinish(WidgetTester tester) =>
      tester.widget<AppButton>(key('repeat-done')).onPressed != null;
  Future<Recurrence?> done(WidgetTester tester) async {
    await tapKey(tester, 'repeat-done');
    return picked?.rule;
  }

  List<String> selected(WidgetTester tester) => [
    for (final t in tester.widgetList<AppSelectTile>(
      find.byType(AppSelectTile),
    ))
      if (t.selected) (t.title as Text).data!,
  ];

  group('고르기', () {
    for (final (label, rule) in [
      ('안 함', null),
      ('매일', const Recurrence(freq: RecurFreq.daily)),
      (
        '매주 수',
        const Recurrence(
          freq: RecurFreq.weekly,
          weekdays: {DateTime.wednesday},
        ),
      ),
      (
        '매월 25일',
        const Recurrence(freq: RecurFreq.monthly, monthly: MonthlyBy.day(25)),
      ),
      (
        '매월 4번째 수',
        const Recurrence(
          freq: RecurFreq.monthly,
          monthly: MonthlyBy.nthWeekday(4, DateTime.wednesday),
        ),
      ),
      (
        '매월 마지막 수',
        const Recurrence(
          freq: RecurFreq.monthly,
          monthly: MonthlyBy.nthWeekday(-1, DateTime.wednesday),
        ),
      ),
      ('매년', const Recurrence(freq: RecurFreq.yearly)),
    ]) {
      testWidgets(label, (tester) async {
        await open(
          tester,
          current: const Recurrence(freq: RecurFreq.daily, interval: 3),
        );
        await tap(tester, label);
        expect(picked, (rule: rule));
      });
    }

    testWidgets('그냥 닫으면 null — 안 함과 다르다', (tester) async {
      await open(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect((closed, picked), (true, null));
    });

    testWidgets('다섯째 주면 마지막 요일만, 말일이면 마지막 날도', (tester) async {
      await open(tester, start: DateTime(2026, 11, 30));
      expect(find.textContaining('번째'), findsNothing);
      await tap(tester, '매월 마지막 날');
      expect(picked!.rule!.monthly, const MonthlyBy.lastDay());

      await open(tester, start: DateTime(2026, 11, 30));
      await tap(tester, '매월 마지막 월');
      expect(
        picked!.rule!.monthly,
        const MonthlyBy.nthWeekday(-1, DateTime.monday),
      );
    });

    for (final (current, checked) in [
      (null, '안 함'),
      // 요일을 적지 않은 규칙은 시작일의 요일이다.
      (const Recurrence(freq: RecurFreq.weekly), '매주 수'),
      (const Recurrence(freq: RecurFreq.daily, count: 5), '직접'),
    ]) {
      testWidgets('지금 것에 체크 — $checked', (tester) async {
        await open(tester, current: current);
        expect(selected(tester), [checked]);
        expect(
          find.text('매일 · 5회'),
          checked == '직접' ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('같은 것을 고르면 있던 규칙 그대로(기준 주까지)', (tester) async {
      const old = Recurrence(
        freq: RecurFreq.weekly,
        weekStart: DateTime.thursday,
      );
      await open(tester, current: old, opened: old);
      await tap(tester, '매주 수');
      expect(picked!.rule, old);
    });
  });

  group('직접', () {
    testWidgets('처음은 매주 시작 요일 — 간격 · 요일 여러 개', (tester) async {
      await open(tester, weekStart: DateTime.monday);
      await tap(tester, '직접');
      await type(tester, 'repeat-interval', '2');
      await tap(tester, '금');
      expect(find.text('2주마다 수, 금'), findsOneWidget);
      expect(
        await done(tester),
        const Recurrence(
          freq: RecurFreq.weekly,
          interval: 2,
          weekdays: {DateTime.wednesday, DateTime.friday},
          weekStart: DateTime.monday,
        ),
      );
    });

    testWidgets('요일은 설정의 주 순서, 마지막 하나는 끌 수 없다', (tester) async {
      await open(tester);
      await tap(tester, '직접');
      expect(
        [
          for (final c in tester.widgetList<FilterChip>(
            find.byType(FilterChip),
          ))
            (c.label as Text).data,
        ],
        ['일', '월', '화', '수', '목', '금', '토'],
      );
      await tap(tester, '수');
      expect((await done(tester))!.weekdays, {DateTime.wednesday});
    });

    testWidgets('간격은 1~99', (tester) async {
      await open(tester);
      await tap(tester, '직접');
      for (final (text, ok) in [
        ('', false),
        ('0', false),
        ('1', true),
        ('99', true),
        ('100', true), // 두 자리까지만 들어간다.
      ]) {
        await type(tester, 'repeat-interval', text);
        expect(canFinish(tester), ok, reason: text);
      }
      await type(tester, 'repeat-interval', '0');
      expect(find.text('1~99 사이로 적어 주세요'), findsOneWidget);
      await type(tester, 'repeat-interval', '99');
      expect((await done(tester))!.interval, 99);
    });

    for (final (unit, freq) in [
      ('일', RecurFreq.daily),
      ('월', RecurFreq.monthly),
      ('년', RecurFreq.yearly),
    ]) {
      testWidgets('단위 $unit', (tester) async {
        await open(tester);
        await tap(tester, '직접');
        await tester.tap(find.widgetWithText(ChoiceChip, unit));
        await tester.pumpAndSettle();
        await type(tester, 'repeat-interval', '3');
        final rule = (await done(tester))!;
        expect((rule.freq, rule.interval), (freq, 3));
        expect(rule.weekdays, isEmpty);
        expect(
          rule.monthly,
          freq == RecurFreq.monthly ? const MonthlyBy.day(25) : null,
        );
      });
    }

    testWidgets('매월의 날 — 지금 규칙의 것은 시작일과 안 맞아도 남는다', (tester) async {
      await open(
        tester,
        current: const Recurrence(
          freq: RecurFreq.monthly,
          interval: 2,
          monthly: MonthlyBy.day(31),
        ),
      );
      await tap(tester, '직접');
      expect(selected(tester), ['매월 31일', '없음']);
      await tap(tester, '매월 마지막 수');
      expect(
        await done(tester),
        const Recurrence(
          freq: RecurFreq.monthly,
          interval: 2,
          monthly: MonthlyBy.nthWeekday(-1, DateTime.wednesday),
        ),
      );
    });

    testWidgets('끝 — 횟수', (tester) async {
      await open(tester);
      await tap(tester, '직접');
      await tapKey(tester, 'repeat-end-count');
      await type(tester, 'repeat-count', '0');
      expect(canFinish(tester), isFalse);
      expect(find.text('1~999 사이로 적어 주세요'), findsOneWidget);
      await type(tester, 'repeat-count', '7');
      final rule = (await done(tester))!;
      expect((rule.count, rule.until), (7, null));
    });

    testWidgets('끝을 바꿔도 알맞은 기본값 · 적은 값이 남는다', (tester) async {
      await open(tester);
      await tap(tester, '직접');
      await tapKey(tester, 'repeat-end-until');
      // 매주면 석 달 뒤.
      expect(find.text('2027년 2월 25일 (목)'), findsOneWidget);
      expect(canFinish(tester), isTrue);
      await tester.tap(find.widgetWithText(ChoiceChip, '일'));
      await tester.pumpAndSettle();
      expect(find.text('12월 25일 (금)'), findsOneWidget);
      await tapKey(tester, 'repeat-end-count');
      expect(find.text('매일 · 10회'), findsOneWidget);
      await type(tester, 'repeat-count', '4');
      await tapKey(tester, 'repeat-end-never');
      expect(find.text('매일'), findsOneWidget);
      await tapKey(tester, 'repeat-end-count');
      final rule = (await done(tester))!;
      expect((rule.count, rule.until), (4, null));
    });

    testWidgets('끝 날짜 — 시작 앞은 고를 수 없다', (tester) async {
      await open(tester);
      await tap(tester, '직접');
      await tapKey(tester, 'repeat-end-until');
      await tapKey(tester, 'repeat-until');
      final picker = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(picker.firstDate, DateTime(2026, 11, 25));
      await tester.tap(find.text('28'));
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      final rule = (await done(tester))!;
      expect((rule.until, rule.count), (DateTime(2027, 2, 28), null));
    });

    testWidgets('규칙에 맞춘 첫 날이 끝 날짜 뒤면 막고 알린다', (tester) async {
      await open(
        tester,
        current: Recurrence(
          freq: RecurFreq.weekly,
          weekdays: const {DateTime.wednesday},
          until: DateTime(2026, 11, 26),
        ),
      );
      await tap(tester, '직접');
      expect(canFinish(tester), isTrue);
      await tap(tester, '금');
      await tap(tester, '수');
      // 첫 금요일은 27일이다.
      expect(
        find.widgetWithText(AppBanner, '반복이 끝나는 날이 첫 일정보다 앞이에요'),
        findsOneWidget,
      );
      expect(canFinish(tester), isFalse);
    });

    group('기준 주', () {
      const old = Recurrence(
        freq: RecurFreq.weekly,
        interval: 2,
        weekdays: {DateTime.wednesday},
        weekStart: DateTime.thursday,
      );

      testWidgets('매주 부분이 그대로면 지킨다 — 끝만 바꿔도', (tester) async {
        await open(tester, current: old, opened: old);
        await tap(tester, '직접');
        expect(await done(tester), old);

        await open(tester, current: old, opened: old);
        await tap(tester, '직접');
        await tapKey(tester, 'repeat-end-count');
        expect(await done(tester), old.copyWith(count: 10));
      });

      testWidgets('이미 매주면 간격 · 요일을 바꿔도 지킨다', (tester) async {
        await open(tester, current: old, opened: old);
        await tap(tester, '직접');
        await type(tester, 'repeat-interval', '3');
        await tap(tester, '금');
        expect(
          await done(tester),
          old.copyWith(
            interval: 3,
            weekdays: {DateTime.wednesday, DateTime.friday},
          ),
        );
      });

      testWidgets('매주가 아니던 것이 매주가 되면 설정의 것', (tester) async {
        const daily = Recurrence(
          freq: RecurFreq.daily,
          weekStart: DateTime.thursday,
        );
        await open(tester, current: daily, opened: daily);
        await tap(tester, '매주 수');
        expect(picked!.rule!.weekStart, DateTime.sunday);
      });

      testWidgets('요일을 더하고 빼도 손대지 않은 회차는 그대로', (tester) async {
        // 11월 6일(금) 시작, 2주마다 화 · 금.
        final start = DateTime(2026, 11, 6, 14);
        const rule = Recurrence(
          freq: RecurFreq.weekly,
          interval: 2,
          weekdays: {DateTime.tuesday, DateTime.friday},
          weekStart: DateTime.thursday,
        );
        List<int> days(Recurrence r) => [
          for (final o in occurrencesOf(
            scheduleEvent(eventContent(start: start), rule: r),
            const [],
            DateTime(2026, 11),
            DateTime(2026, 12),
          ))
            o.content.start.day,
        ];
        expect(days(rule), [6, 10, 20, 24]);
        await open(tester, start: start, current: rule, opened: rule);
        await tap(tester, '직접');
        await tap(tester, '토');
        expect(days((await done(tester))!), [6, 7, 10, 20, 21, 24]);

        await open(tester, start: start, current: rule, opened: rule);
        await tap(tester, '직접');
        await tap(tester, '화');
        expect(days((await done(tester))!), [6, 20]);
      });

      testWidgets('바꿨다가 처음 것으로 되돌리면 처음 기준 주', (tester) async {
        await open(
          tester,
          current: old.copyWith(
            weekdays: {DateTime.friday},
            weekStart: DateTime.sunday,
          ),
          opened: old,
        );
        await tap(tester, '직접');
        await tap(tester, '수');
        await tap(tester, '금');
        expect(await done(tester), old);
      });
    });

    testWidgets('요일은 온 이름과 고른 상태로 읽힌다', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      await tap(tester, '직접');
      expect(
        tester.getSemantics(find.widgetWithText(FilterChip, '수')),
        isSemantics(label: '수요일', isSelected: true),
      );
      handle.dispose();
    });
  });

  for (final locale in const [Locale('ko'), Locale('en'), Locale('ja')]) {
    testWidgets('360dp · 글자 1.3배 · 다크에서 넘치지 않는다($locale)', (tester) async {
      await open(
        tester,
        start: DateTime(2026, 11, 30),
        current: Recurrence(
          freq: RecurFreq.weekly,
          interval: 2,
          weekdays: const {1, 2, 3, 4, 5, 6, 7},
          until: DateTime(2027, 12, 30),
        ),
        locale: locale,
        dark: true,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byType(AppSelectTile).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppSelectTile).last);
      await tester.pumpAndSettle();
      expect(key('repeat-done'), findsOneWidget);
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 4; i++) {
        await tester.ensureVisible(find.byType(ChoiceChip).at(i));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ChoiceChip).at(i));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tapKey(tester, 'repeat-end-count');
      expect(tester.takeException(), isNull);
    });
  }
}
