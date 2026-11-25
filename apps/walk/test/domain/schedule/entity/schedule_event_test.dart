import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_exception.dart';
import 'package:walk/domain/schedule/entity/recurrence.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';

EventContent content({
  String categoryId = 'default',
  String title = '회의',
  String note = '',
  String place = '',
  double? lat,
  double? lng,
  bool allDay = false,
  DateTime? start,
  DateTime? end,
  List<int> reminders = const [10],
}) => EventContent(
  categoryId: categoryId,
  title: title,
  note: note,
  place: place,
  lat: lat,
  lng: lng,
  allDay: allDay,
  start: start ?? DateTime(2026, 11, 24, 19),
  end: end ?? DateTime(2026, 11, 24, 20),
  reminders: reminders,
);

void main() {
  group('changedFields', () {
    test('같으면 비어 있다', () {
      expect(changedFields(content(), content()), isEmpty);
    });

    test('장소 글만 바뀌어도 {place}', () {
      expect(changedFields(content(), content(place: '카페')), {
        EventField.place,
      });
    });

    test('좌표만 바뀌어도 {place}', () {
      expect(changedFields(content(), content(lat: 37.5, lng: 127)), {
        EventField.place,
      });
    });

    test('칸마다 하나씩', () {
      expect(changedFields(content(), content(categoryId: 'x')), {
        EventField.category,
      });
      expect(changedFields(content(), content(title: 'a')), {EventField.title});
      expect(changedFields(content(), content(note: 'a')), {EventField.note});
      expect(changedFields(content(), content(allDay: true)), {
        EventField.allDay,
      });
      expect(
        changedFields(content(), content(start: DateTime(2026, 11, 24, 18))),
        {EventField.start},
      );
      expect(
        changedFields(content(), content(end: DateTime(2026, 11, 24, 21))),
        {EventField.end},
      );
      expect(changedFields(content(), content(reminders: [5, 10])), {
        EventField.reminders,
      });
    });

    test('여러 칸', () {
      expect(changedFields(content(), content(title: 'a', note: 'b')), {
        EventField.title,
        EventField.note,
      });
    });
  });

  group('freezed 동등', () {
    test('List 칸은 깊게 비교한다', () {
      expect(content(reminders: [5, 10]), content(reminders: [5, 10]));
      expect(content(reminders: [5, 10]), isNot(content(reminders: [5])));
    });

    test('Recurrence 의 Set 칸은 깊게 비교한다', () {
      expect(
        Recurrence(
          freq: RecurFreq.weekly,
          weekdays: {DateTime.tuesday, DateTime.thursday},
        ),
        Recurrence(
          freq: RecurFreq.weekly,
          weekdays: {DateTime.thursday, DateTime.tuesday},
        ),
      );
    });

    test('ScheduleEvent · EventException', () {
      final now = DateTime(2026, 11, 24);
      ScheduleEvent ev() => ScheduleEvent(
        id: 'e',
        content: content(),
        rule: const Recurrence(freq: RecurFreq.daily),
        createdAt: now,
        updatedAt: now,
      );
      expect(ev(), ev());
      EventException ex() => EventException(
        eventId: 'e',
        occurrenceDay: now,
        cancelled: false,
        overrideContent: content(),
        updatedAt: now,
      );
      expect(ex(), ex());
    });
  });

  test('normalizeReminders — 오름차순 · 중복 없음 · 음수 없음 · 가까운 5개', () {
    expect(normalizeReminders([30, 10, 10, 0]), [0, 10, 30]);
    expect(normalizeReminders([60, 5, 1440, 30, 10, 0]), [0, 5, 10, 30, 60]);
    expect(normalizeReminders([-5, 10]), [10]);
    expect(normalizeReminders([]), isEmpty);
    expect(
      normalizeReminders([
        10,
        kMaxReminderMinutes,
        kMaxReminderMinutes + 1,
        9223372036854775807,
      ]),
      [10, kMaxReminderMinutes],
    );
  });

  test('shiftDays — 시각과 달력 길이를 지키며 날짜만', () {
    final c = EventContent(
      categoryId: 'c',
      title: '밤샘',
      note: '',
      place: '',
      allDay: false,
      start: DateTime(2026, 2, 27, 22, 30),
      end: DateTime(2026, 2, 28, 1),
      reminders: const [10],
    );
    expect(
      shiftDays(c, 10),
      c.copyWith(
        start: DateTime(2026, 3, 9, 22, 30),
        end: DateTime(2026, 3, 10, 1),
      ),
    );
    expect(shiftDays(c, -58).start, DateTime(2025, 12, 31, 22, 30));
    expect(shiftDays(c, 0), c);
  });
}
