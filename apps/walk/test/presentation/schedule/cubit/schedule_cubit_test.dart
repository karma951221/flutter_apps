import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/repository/schedule_preferences.dart';
import 'package:walk/presentation/schedule/cubit/schedule_cubit.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';

void main() {
  late FakeScheduleRepository repo;
  late SpyScheduleUseCase useCase;
  late FakeSchedulePreferences prefs;
  late MutableClock clock;
  late ScheduleCubit cubit;

  setUp(() {
    repo = FakeScheduleRepository();
    useCase = SpyScheduleUseCase(repo);
    prefs = FakeSchedulePreferences();
    clock = MutableClock(DateTime(2026, 11, 25, 10));
    cubit = ScheduleCubit(useCase, prefs, clock);
  });
  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  List<String> titles() => [
    for (final o in cubit.state.occurrences) o.content.title,
  ];
  void addEvent(String title, DateTime start, {String? categoryId}) =>
      repo.stored.add(
        scheduleEvent(
          eventContent(
            title: title,
            start: start,
            categoryId: categoryId ?? kDefaultCategoryId,
          ),
          id: title,
        ),
      );
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('처음 — 마지막 보기 · 오늘을 고르고 아직 읽지 않았다', () {
    expect(cubit.state.view, ScheduleView.month);
    expect(cubit.state.today, DateTime(2026, 11, 25));
    expect(cubit.state.selectedDay, DateTime(2026, 11, 25));
    expect(cubit.state.anchor, DateTime(2026, 11));
    expect(cubit.state.weekStart, DateTime.sunday);
    expect(cubit.state.loading, isTrue);
    expect(cubit.state.loaded, isFalse);
    expect(useCase.ranges, isEmpty);
  });

  test('기억해 둔 보기로 시작한다', () async {
    prefs.lastView = ScheduleView.list;
    final other = ScheduleCubit(useCase, prefs, clock);
    addTearDown(other.close);
    expect(other.state.view, ScheduleView.list);
  });

  test('load — 보이는 달 앞뒤 한 달을 펼친다', () async {
    addEvent('회의', DateTime(2026, 11, 25, 14));
    await cubit.load();

    expect(useCase.ranges, [(DateTime(2026, 10), DateTime(2027))]);
    expect(titles(), ['회의']);
    expect(cubit.state.categories, {kDefaultCategoryId: defaultCategory});
    expect(cubit.state.hasEvents, isTrue);
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.failure, isNull);
  });

  test('일정이 하나도 없으면 hasEvents 가 false', () async {
    await cubit.load();
    expect(cubit.state.hasEvents, isFalse);
  });

  test('숨긴 분류의 일정은 없다', () async {
    repo.storedCategories = [
      defaultCategory,
      eventCategory('work', visible: false),
    ];
    addEvent('보임', DateTime(2026, 11, 25, 9));
    addEvent('숨김', DateTime(2026, 11, 25, 9), categoryId: 'work');
    await cubit.load();

    expect(titles(), ['보임']);
    expect(cubit.state.hiddenCategories, 1);
  });

  test('분류를 숨기거나 보이면 숨긴 분류의 수가 따라간다', () async {
    addEvent('회의', DateTime(2026, 11, 25, 9));
    await cubit.load();
    expect(cubit.state.hiddenCategories, 0);
    await useCase.saveCategory(defaultCategory.copyWith(visible: false));
    await settle();
    expect(cubit.state.hiddenCategories, 1);
  });

  group('달 넘김', () {
    test('다음 달 — 그 달 앞뒤를 다시 펼치고 1일을 고른다', () async {
      await cubit.load();
      await cubit.next();

      expect(cubit.state.anchor, DateTime(2026, 12));
      expect(cubit.state.selectedDay, DateTime(2026, 12));
      expect(useCase.ranges.last, (DateTime(2026, 11), DateTime(2027, 2)));
    });

    test('이번 달로 돌아오면 오늘을 고른다', () async {
      await cubit.next();
      await cubit.previous();

      expect(cubit.state.anchor, DateTime(2026, 11));
      expect(cubit.state.selectedDay, DateTime(2026, 11, 25));
    });

    test('연도를 넘는다', () async {
      await cubit.showMonth(DateTime(2027, 1, 9));
      expect(cubit.state.anchor, DateTime(2027));
      await cubit.previous();
      expect(cubit.state.anchor, DateTime(2026, 12));
    });

    test('이미 보이는 달이면 고른 날을 건드리지 않는다', () async {
      await cubit.selectDay(DateTime(2026, 11, 3));
      await cubit.showMonth(DateTime(2026, 11));
      expect(cubit.state.selectedDay, DateTime(2026, 11, 3));
    });

    test('빠르게 넘기면 늦게 온 앞 달의 답은 버린다', () async {
      addEvent('12월', DateTime(2026, 12, 5, 9));
      addEvent('3월', DateTime(2027, 3, 5, 9));
      useCase.gated = true;
      final first = cubit.next(); // 2026-12 → [11월, 2월)
      final second = cubit.showMonth(DateTime(2027, 2)); // → [1월, 4월)
      useCase.release(1);
      await second;
      expect(titles(), ['3월']);
      expect(cubit.state.loading, isFalse);

      useCase.release(0);
      await first;
      expect(titles(), ['3월']);
      expect(cubit.state.anchor, DateTime(2027, 2));
    });

    test('늦게 온 앞 달의 실패도 버린다', () async {
      useCase.gated = true;
      final first = cubit.next();
      final second = cubit.next();
      useCase.release(1);
      await second;
      repo.failure = StateError('db');
      useCase.release(0);
      await first;

      expect(cubit.state.failure, isNull);
    });
  });

  group('날짜 고르기', () {
    test('같은 달이면 다시 읽지 않는다', () async {
      await cubit.load();
      await cubit.selectDay(DateTime(2026, 11, 3, 18));

      expect(cubit.state.selectedDay, DateTime(2026, 11, 3));
      expect(useCase.ranges, hasLength(1));
    });

    test('칸에 걸친 다른 달의 날이면 그 달로 넘어간다', () async {
      await cubit.load();
      await cubit.selectDay(DateTime(2026, 12, 2));

      expect(cubit.state.selectedDay, DateTime(2026, 12, 2));
      expect(cubit.state.anchor, DateTime(2026, 12));
      expect(useCase.ranges.last, (DateTime(2026, 11), DateTime(2027, 2)));
    });
  });

  group('보기', () {
    test('고른 보기를 기억한다', () async {
      await cubit.setView(ScheduleView.list);
      expect(cubit.state.view, ScheduleView.list);
      expect(prefs.lastView, ScheduleView.list);
    });

    test('목록은 오늘부터 1년을 펼친다', () async {
      await cubit.setView(ScheduleView.list);
      expect(useCase.ranges, [
        (DateTime(2026, 11, 25), DateTime(2027, 11, 25)),
      ]);
    });

    test('목록에서 월로 돌아오면 고른 날의 달', () async {
      await cubit.selectDay(DateTime(2026, 12, 2));
      await cubit.setView(ScheduleView.list);
      await cubit.setView(ScheduleView.month);
      expect(cubit.state.anchor, DateTime(2026, 12));
      expect(useCase.ranges.last, (DateTime(2026, 11), DateTime(2027, 2)));
    });

    group('주', () {
      setUp(() => prefs.lastView = ScheduleView.week);
      ScheduleCubit week() {
        final c = ScheduleCubit(useCase, prefs, clock);
        addTearDown(c.close);
        return c;
      }

      test('고른 날이 든 주와 앞뒤 한 주를 펼친다', () async {
        final c = week();
        expect(c.state.anchor, DateTime(2026, 11, 22));
        await c.load();
        expect(useCase.ranges, [
          (DateTime(2026, 11, 15), DateTime(2026, 12, 6)),
        ]);
      });

      test('7일씩 넘기고 요일을 지킨다', () async {
        final c = week();
        await c.next();
        expect(c.state.selectedDay, DateTime(2026, 12, 2));
        expect(c.state.anchor, DateTime(2026, 11, 29));
        expect(useCase.ranges.last, (
          DateTime(2026, 11, 22),
          DateTime(2026, 12, 13),
        ));
        await c.previous();
        expect(c.state.selectedDay, DateTime(2026, 11, 25));
        expect(c.state.anchor, DateTime(2026, 11, 22));
      });

      test('같은 주의 다른 날을 고르면 다시 읽지 않는다', () async {
        final c = week();
        await c.load();
        await c.selectDay(DateTime(2026, 11, 28));
        expect(c.state.selectedDay, DateTime(2026, 11, 28));
        expect(c.state.anchor, DateTime(2026, 11, 22));
        expect(useCase.ranges, hasLength(1));
        await c.selectDay(DateTime(2026, 11, 29));
        expect(c.state.anchor, DateTime(2026, 11, 29));
        expect(useCase.ranges, hasLength(2));
      });

      test('주 시작 설정을 따르고, 바뀌면 다시 볼 때 따라간다', () async {
        prefs.weekStart = DateTime.monday;
        final c = week();
        expect(c.state.anchor, DateTime(2026, 11, 23));
        await c.selectDay(DateTime(2026, 11, 22)); // 일요일은 앞 주
        expect(c.state.anchor, DateTime(2026, 11, 16));

        prefs.weekStart = DateTime.sunday;
        await c.shown();
        expect(c.state.selectedDay, DateTime(2026, 11, 22));
        expect(c.state.anchor, DateTime(2026, 11, 22));
        expect(useCase.ranges.last, (
          DateTime(2026, 11, 15),
          DateTime(2026, 12, 6),
        ));
      });

      test('빠르게 넘기면 늦게 온 앞 주의 답은 버린다', () async {
        addEvent('앞', DateTime(2026, 11, 30, 9));
        addEvent('뒤', DateTime(2026, 12, 20, 9));
        useCase.gated = true;
        final c = week();
        final first = c.next(); // 11/29 주
        final second = c.next(); // 12/6 주 → [11/29, 12/20)
        useCase.release(1);
        await second;
        useCase.release(0);
        await first;
        expect([for (final o in c.state.occurrences) o.content.title], ['앞']);
        expect(c.state.anchor, DateTime(2026, 12, 6));
      });

      test('오늘로 돌아온다', () async {
        final c = week();
        await c.next();
        await c.next();
        await c.today();
        expect(c.state.selectedDay, DateTime(2026, 11, 25));
        expect(c.state.anchor, DateTime(2026, 11, 22));
      });
    });

    test('일 — 하루씩 넘기고 앞뒤 하루를 펼친다', () async {
      await cubit.setView(ScheduleView.day);
      expect(cubit.state.anchor, DateTime(2026, 11, 25));
      expect(useCase.ranges.last, (
        DateTime(2026, 11, 24),
        DateTime(2026, 11, 27),
      ));
      for (var i = 0; i < 6; i++) {
        await cubit.next();
      }
      expect(cubit.state.anchor, DateTime(2026, 12));
      await cubit.previous();
      expect(cubit.state.anchor, DateTime(2026, 11, 30));
      expect(cubit.state.selectedDay, DateTime(2026, 11, 30));
    });

    test('보기를 바꿔도 고른 날을 지킨다', () async {
      await cubit.selectDay(DateTime(2026, 12, 2));
      for (final (view, anchor) in [
        (ScheduleView.week, DateTime(2026, 11, 29)),
        (ScheduleView.day, DateTime(2026, 12, 2)),
        (ScheduleView.list, DateTime(2026, 12, 2)),
        (ScheduleView.week, DateTime(2026, 11, 29)),
        (ScheduleView.month, DateTime(2026, 12)),
      ]) {
        await cubit.setView(view);
        expect(cubit.state.selectedDay, DateTime(2026, 12, 2));
        expect(cubit.state.anchor, anchor, reason: view.name);
      }
    });
  });

  group('목록의 지난 일정', () {
    test('한 번에 한 달씩 — 처음엔 이번 달 1일부터, 다음은 앞 달', () async {
      await cubit.setView(ScheduleView.list);
      await cubit.loadEarlier();
      expect(cubit.state.listFrom, DateTime(2026, 11));
      await cubit.loadEarlier();
      expect(cubit.state.listFrom, DateTime(2026, 10));
    });

    test('오늘이 1일이면 처음부터 앞 달', () async {
      clock.value = DateTime(2026, 12, 1, 9);
      final other = ScheduleCubit(useCase, prefs, clock);
      addTearDown(other.close);
      await other.setView(ScheduleView.list);
      await other.loadEarlier();
      expect(other.state.listFrom, DateTime(2026, 11));
    });

    test('400일이 넘으면 나눠 펼치고, 나눈 자리에 걸친 일정은 하나로 본다', () async {
      repo.stored.add(
        scheduleEvent(
          eventContent(
            title: '긴 것',
            allDay: true,
            start: DateTime(2026),
            end: DateTime(2027, 10),
          ),
        ),
      );
      await cubit.setView(ScheduleView.list);
      for (var i = 0; i < 4; i++) {
        await cubit.loadEarlier();
      }
      useCase.ranges.clear();
      await cubit.load();

      expect(useCase.ranges, hasLength(2));
      expect(useCase.ranges.first.$1, DateTime(2026, 8));
      expect(useCase.ranges.first.$2, useCase.ranges.last.$1);
      expect(useCase.ranges.last.$2, DateTime(2027, 11, 25));
      expect(titles(), ['긴 것']);
    });

    test('읽는 중이면 겹쳐 부르지 않는다', () async {
      await cubit.setView(ScheduleView.list);
      useCase.gated = true;
      final first = cubit.loadEarlier();
      final second = cubit.loadEarlier();
      useCase.release(0);
      await Future.wait([first, second]);
      expect(cubit.state.listFrom, DateTime(2026, 11));
    });
  });

  group('오늘', () {
    test('today — 오늘과 이번 달로 돌아온다', () async {
      await cubit.showMonth(DateTime(2027, 5));
      await cubit.today();
      expect(cubit.state.selectedDay, DateTime(2026, 11, 25));
      expect(cubit.state.anchor, DateTime(2026, 11));
    });

    test('shown — 날이 바뀌었으면 오늘 · 오늘을 고른 자리 · 목록 시작이 옮겨진다', () async {
      await cubit.setView(ScheduleView.list);
      clock.value = DateTime(2026, 12, 1, 0, 5);
      await cubit.shown();

      expect(cubit.state.today, DateTime(2026, 12));
      expect(cubit.state.selectedDay, DateTime(2026, 12));
      expect(cubit.state.listFrom, DateTime(2026, 12));
      expect(useCase.ranges.last, (DateTime(2026, 12), DateTime(2027, 12)));
    });

    test('shown — 다른 날을 보고 있었으면 그대로', () async {
      await cubit.selectDay(DateTime(2026, 11, 3));
      clock.value = DateTime(2026, 11, 26, 8);
      await cubit.shown();

      expect(cubit.state.today, DateTime(2026, 11, 26));
      expect(cubit.state.selectedDay, DateTime(2026, 11, 3));
    });

    test('shown — 바뀐 주 시작을 읽고 일정도 다시 읽는다', () async {
      await cubit.load();
      prefs.weekStart = DateTime.monday;
      addEvent('복원', DateTime(2026, 11, 25, 9)); // 백업 복원은 변경 알림이 없다
      await cubit.shown();

      expect(cubit.state.weekStart, DateTime.monday);
      expect(titles(), ['복원']);
    });
  });

  test('다른 화면이 저장하면 다시 읽는다', () async {
    await cubit.load();
    await useCase.saveEvent(
      scheduleEvent(
        eventContent(title: '새 일정', start: DateTime(2026, 11, 25, 9)),
      ),
    );
    await settle();

    expect(titles(), ['새 일정']);
    expect(cubit.state.hasEvents, isTrue);
  });

  group('실패', () {
    test('읽지 못하면 Failure 로 알리고, 다시 읽으면 지워진다', () async {
      repo.failure = const FormatException('wall clock');
      await cubit.load();
      expect(cubit.state.failure, const Failure.unknown());
      expect(cubit.state.loading, isFalse);

      repo.failure = null;
      addEvent('회의', DateTime(2026, 11, 25, 9));
      await cubit.load();
      expect(cubit.state.failure, isNull);
      expect(titles(), ['회의']);
    });

    test('닫힌 뒤에 온 답은 버린다', () async {
      useCase.gated = true;
      final load = cubit.load();
      await cubit.close();
      useCase.release(0);
      await load;
    });
  });

  group('알림', () {
    test('알림이 붙은 안 끝난 일정이 있는지 함께 읽는다', () async {
      await cubit.load();
      expect(cubit.state.hasReminders, isFalse);
      await useCase.saveEvent(
        scheduleEvent(
          eventContent(start: DateTime(2036)).copyWith(reminders: [10]),
        ),
      );
      await settle();
      expect(cubit.state.hasReminders, isTrue);
    });

    test('걸지 못하면 다음에 될 때까지 알린다', () async {
      expect(cubit.state.remindersFailed, isFalse);
      useCase.reminders.failure = Exception('not_armed');
      await useCase.saveCategory(eventCategory('work'));
      await settle();
      expect(cubit.state.remindersFailed, isTrue);
      await cubit.load();
      expect(cubit.state.remindersFailed, isTrue);

      useCase.reminders.failure = null;
      await useCase.syncReminders();
      await settle();
      expect(cubit.state.remindersFailed, isFalse);
    });

    test('만들기 전에 실패한 것도 안다', () async {
      useCase.reminders.failure = Exception('not_armed');
      await useCase.saveCategory(eventCategory('work'));
      await settle();
      final other = ScheduleCubit(useCase, prefs, clock);
      addTearDown(other.close);
      expect(other.state.remindersFailed, isTrue);
    });
  });
}
