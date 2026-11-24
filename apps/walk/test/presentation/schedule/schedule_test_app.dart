import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/alarm/holiday/holiday_calendar.dart';
import 'package:walk/presentation/theme/walk_theme.dart';

/// 일정 위젯 테스트 공용 앱 — 걷기 테마 · 24시간제 · 기본 360×640.
Future<void> pumpScheduleApp(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('ko'),
  bool dark = false,
  Size size = const Size(360, 640),
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? WalkTheme.dark() : WalkTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // 얹힌 화면 · 시트에도 같은 설정이 가도록 내비게이터 위에서 준다.
      builder: (context, navigator) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          alwaysUse24HourFormat: true,
          textScaler: TextScaler.linear(textScale),
        ),
        child: navigator!,
      ),
      home: Scaffold(body: child),
    ),
  );
  await tester.pumpAndSettle();
}

/// [days] 만 공휴일인 달력.
class FakeHolidayCalendar implements HolidayCalendar {
  FakeHolidayCalendar([this.days = const {}]);

  final Map<DateTime, String> days;

  @override
  String? nameOf(DateTime date) =>
      days[DateTime(date.year, date.month, date.day)];

  @override
  HolidaySource get source =>
      const HolidaySource.bundled(firstYear: 2026, lastYear: 2027);
}
