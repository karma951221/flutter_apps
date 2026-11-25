import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/usecase/new_event_start.dart';

void main() {
  final now = DateTime(2026, 11, 25, 14, 20, 30);

  test('오늘이면 다음 정각', () {
    expect(
      newEventStart(DateTime(2026, 11, 25), now),
      DateTime(2026, 11, 25, 15),
    );
  });

  test('정각이면 그다음 정각', () {
    expect(
      newEventStart(DateTime(2026, 11, 25), DateTime(2026, 11, 25, 14)),
      DateTime(2026, 11, 25, 15),
    );
  });

  test('밤 11시 뒤면 다음 날 0시 — 월말 · 연말도 넘어간다', () {
    expect(
      newEventStart(DateTime(2026, 11, 25), DateTime(2026, 11, 25, 23, 5)),
      DateTime(2026, 11, 26),
    );
    expect(
      newEventStart(DateTime(2026, 12, 31), DateTime(2026, 12, 31, 23, 59)),
      DateTime(2027),
    );
  });

  test('오늘이 아니면(지난 날 · 앞날) 9시', () {
    expect(
      newEventStart(DateTime(2026, 11, 26), now),
      DateTime(2026, 11, 26, 9),
    );
    expect(
      newEventStart(DateTime(2026, 11, 24), now),
      DateTime(2026, 11, 24, 9),
    );
  });

  test('고른 날의 시각은 보지 않는다', () {
    expect(
      newEventStart(DateTime(2026, 11, 26, 18, 30), now),
      DateTime(2026, 11, 26, 9),
    );
  });

  test('newEventContent — 1시간 · 기본 분류 · 기본 알림', () {
    final c = newEventContent(DateTime(2026, 12, 31, 23), reminder: 10);
    expect(c.start, DateTime(2026, 12, 31, 23));
    expect(c.end, DateTime(2027));
    expect(c.allDay, isFalse);
    expect(c.categoryId, kDefaultCategoryId);
    expect(c.reminders, [10]);
    expect((c.title, c.note, c.place), ('', '', ''));
    expect(
      newEventContent(DateTime(2026, 11, 25, 9), reminder: null).reminders,
      isEmpty,
    );
  });

  group('newEventSlot — 누른 자리의 30분 칸', () {
    final day = DateTime(2026, 11, 25);
    for (final (minute, expected) in [
      (0, DateTime(2026, 11, 25)),
      (29, DateTime(2026, 11, 25)),
      (14 * 60 + 29, DateTime(2026, 11, 25, 14)),
      (14 * 60 + 30, DateTime(2026, 11, 25, 14, 30)),
      (14 * 60 + 40, DateTime(2026, 11, 25, 14, 30)),
      (23 * 60 + 40, DateTime(2026, 11, 25, 23, 30)),
      (24 * 60, DateTime(2026, 11, 25, 23, 30)),
      (-5, DateTime(2026, 11, 25)),
    ]) {
      test('$minute분', () => expect(newEventSlot(day, minute), expected));
    }

    // TZ=America/New_York 로도 돌린다.
    test('DST 날에도 벽시계', () {
      for (final d in [DateTime(2026, 3, 8), DateTime(2026, 11)]) {
        expect(
          newEventSlot(d, 14 * 60 + 40),
          DateTime(d.year, d.month, d.day, 14, 30),
        );
      }
    });

    test('23:30 이면 다음 날 0:30 까지', () {
      final c = newEventContent(newEventSlot(day, 23 * 60 + 40), reminder: 10);
      expect(c.start, DateTime(2026, 11, 25, 23, 30));
      expect(c.end, DateTime(2026, 11, 26, 0, 30));
    });
  });

  test('newAllDayContent — 그날 하루 · 종일 기본 알림', () {
    final c = newAllDayContent(DateTime(2026, 11, 25), reminder: 1440);
    expect(c.allDay, isTrue);
    expect(c.start, DateTime(2026, 11, 25));
    expect(c.end, DateTime(2026, 11, 25));
    expect(c.categoryId, kDefaultCategoryId);
    expect(c.reminders, [1440]);
    expect(
      newAllDayContent(DateTime(2026, 11, 25), reminder: null).reminders,
      isEmpty,
    );
  });
}
