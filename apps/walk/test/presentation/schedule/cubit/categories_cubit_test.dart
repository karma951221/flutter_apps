import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/presentation/schedule/cubit/categories_cubit.dart';
import 'package:walk/presentation/schedule/cubit/schedule_cubit.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';

void main() {
  late FakeScheduleRepository repo;
  late SpyScheduleUseCase useCase;
  late CategoriesCubit cubit;

  setUp(() {
    repo = FakeScheduleRepository();
    useCase = SpyScheduleUseCase(repo);
    cubit = CategoriesCubit(useCase, SeqIds());
  });
  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);
  List<String> names() => [for (final c in cubit.state.categories) c.name];

  test('읽으면 분류 목록, 바뀌면 다시 읽는다', () async {
    expect(cubit.state.loading, isTrue);
    await cubit.load();
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.categories, [defaultCategory]);

    repo.storedCategories = [defaultCategory, eventCategory('work')];
    repo.notify();
    await settle();
    expect(names(), ['', '업무']);
  });

  test('못 읽으면 failed, 다시 읽으면 풀린다', () async {
    repo.categoryFailure = Exception('io');
    await cubit.load();
    expect(cubit.state.failed, isTrue);
    expect(cubit.state.loading, isFalse);

    repo.categoryFailure = null;
    await cubit.load();
    expect(cubit.state.failed, isFalse);
  });

  test('새 분류 — 다듬은 이름 · 색으로 맨 뒤에, 보이고 기본이 아니다', () async {
    repo.storedCategories = [
      defaultCategory,
      eventCategory('work').copyWith(sort: 4),
    ];
    await cubit.load();
    expect(await cubit.add(name: ' 운동 ', color: 2), isTrue);
    await settle();

    final added = cubit.state.categories.last;
    expect(added.id, 'id-1');
    expect(added.name, '운동');
    expect(added.color, 2);
    expect(added.sort, 5);
    expect(added.visible, isTrue);
    expect(added.isDefault, isFalse);
  });

  test('새 분류의 처음 색 — 안 쓴 것부터, 다 쓰면 0', () async {
    expect(cubit.suggestedColor, 0);
    await cubit.load();
    expect(cubit.suggestedColor, 1);

    repo.storedCategories = [
      for (var i = 0; i < 8; i++) eventCategory('$i', color: i),
    ];
    await cubit.load();
    expect(cubit.suggestedColor, 0);
  });

  test('이름 · 색을 고친다 — 나머지는 그대로', () async {
    final work = eventCategory('work', visible: false);
    repo.storedCategories = [defaultCategory, work];
    await cubit.load();
    expect(await cubit.edit(work, name: '회사 ', color: 6), isTrue);
    await settle();
    expect(cubit.state.categories.last, work.copyWith(name: '회사', color: 6));
  });

  test('기본 분류의 이름을 바꿨다가 비울 수 있다', () async {
    await cubit.load();
    await cubit.edit(defaultCategory, name: '집', color: 0);
    await settle();
    expect(names(), ['집']);
    await cubit.edit(cubit.state.categories.single, name: '  ', color: 0);
    await settle();
    expect(cubit.state.categories, [defaultCategory]);
  });

  test('숨기면 월 화면에서 빠지고, 보이면 돌아온다', () async {
    final work = eventCategory('work');
    repo
      ..storedCategories = [defaultCategory, work]
      ..stored.addAll([
        scheduleEvent(
          eventContent(title: '남음', start: DateTime(2026, 11, 25, 9)),
          id: 'a',
        ),
        scheduleEvent(
          eventContent(
            title: '회의',
            categoryId: 'work',
            start: DateTime(2026, 11, 25, 10),
          ),
          id: 'b',
        ),
      ]);
    final month = ScheduleCubit(
      useCase,
      FakeSchedulePreferences(),
      MutableClock(DateTime(2026, 11, 25, 10)),
    );
    addTearDown(month.close);
    List<String> titles() => [
      for (final o in month.state.occurrences) o.content.title,
    ];
    await month.load();
    await cubit.load();
    expect(titles(), ['남음', '회의']);

    expect(await cubit.setVisible(work, false), isTrue);
    await settle();
    expect(titles(), ['남음']);
    expect(cubit.state.categories.last.visible, isFalse);

    await cubit.setVisible(cubit.state.categories.last, true);
    await settle();
    expect(titles(), ['남음', '회의']);
  });

  test('지우면 그 일정은 기본 분류로', () async {
    repo
      ..storedCategories = [defaultCategory, eventCategory('work')]
      ..stored.add(
        scheduleEvent(
          eventContent(categoryId: 'work', start: DateTime(2026, 11, 25)),
        ),
      );
    await cubit.load();
    expect(await cubit.delete('work'), isTrue);
    await settle();
    expect(cubit.state.categories, [defaultCategory]);
    expect(repo.stored.single.content.categoryId, kDefaultCategoryId);
  });

  test('쓰지 못하면 false', () async {
    final work = eventCategory('work');
    repo
      ..storedCategories = [defaultCategory, work]
      ..writeFailure = Exception('io');
    await cubit.load();
    expect(await cubit.add(name: 'x', color: 0), isFalse);
    expect(await cubit.edit(work, name: 'x', color: 0), isFalse);
    expect(await cubit.setVisible(work, false), isFalse);
    expect(await cubit.delete('work'), isFalse);
    expect(await cubit.delete(kDefaultCategoryId), isFalse);
    expect(cubit.state.categories, [defaultCategory, work]);
  });
}
