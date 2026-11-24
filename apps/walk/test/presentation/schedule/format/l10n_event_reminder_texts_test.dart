import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/reminder_plan.dart';
import 'package:walk/presentation/schedule/format/l10n_event_reminder_texts.dart';

import '../../../support/schedule_fakes.dart';

/// 날짜 기호를 아무도 올리지 않은 채 시작한다(헤드리스 엔진 — `MaterialApp` 이 없다).
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 11, 25, 10);
  const texts = L10nEventReminderTexts();

  void language(Locale locale) =>
      binding.platformDispatcher.localesTestValue = [locale];
  setUp(() => language(const Locale('ko', 'KR')));
  tearDown(binding.platformDispatcher.clearLocalesTestValue);

  Future<({String title, String body})> textOf(
    EventContent content, {
    int before = 10,
    bool is24Hour = false,
  }) async {
    final plan = planReminders(
      events: [
        scheduleEvent(content.copyWith(reminders: [before])),
      ],
      exceptions: const {},
      now: now,
      allDayMinuteOfDay: 540,
    );
    await texts.prepare();
    final r = [...plan.future, ...plan.due].single;
    return (
      title: texts.title(r),
      body: texts.body(r, now, is24Hour: is24Hour),
    );
  }

  DateTime at(int day, int hour) => DateTime(2026, 11, day, hour);

  test('제목 · 시각 · 장소', () async {
    expect(
      await textOf(
        eventContent(
          title: '저녁',
          place: '강남역',
          start: at(26, 19),
          end: at(26, 21),
        ),
      ),
      (title: '저녁', body: '오늘 오후 7:00–오후 9:00 · 강남역'),
    );
  });

  test('24시간제면 24시간제로', () async {
    final text = await textOf(
      eventContent(start: at(26, 19), end: at(26, 21)),
      is24Hour: true,
    );
    expect(text.body, '오늘 19:00–21:00');
  });

  test('제목이 비면 (제목 없음), 장소가 비면 시각만', () async {
    expect(
      await textOf(
        eventContent(title: '', place: ' ', start: at(26, 19), end: at(26, 19)),
      ),
      (title: '(제목 없음)', body: '오늘 오후 7:00'),
    );
  });

  test('오늘 · 내일은 알림이 뜨는 날 기준', () async {
    final text = await textOf(eventContent(start: at(30, 19)), before: 1440);
    expect(text.body, startsWith('내일 '));
  });

  test('이미 지난 알림은 지금 기준 — 어제 놓친 하루 전 알림을 오늘 띄워도 오늘', () async {
    final text = await textOf(eventContent(start: at(25, 19)), before: 1440);
    expect(text.body, startsWith('오늘 '));
  });

  test('종일', () async {
    final text = await textOf(
      eventContent(allDay: true, start: at(26, 0)),
      before: 1440,
    );
    expect(text.body, '내일 종일');
  });

  test('기기 언어가 바뀌면 다음부터 그 언어', () async {
    await textOf(eventContent(start: at(26, 19)));
    language(const Locale('en', 'US'));
    final text = await textOf(eventContent(title: '', start: at(26, 19)));
    expect(text.title, '(No title)');
    expect(text.body, matches(r'^Today 7:00.PM'));
  });
}
