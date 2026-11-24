import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/presentation/schedule/cubit/schedule_trash_cubit.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/schedule_fakes.dart';

void main() {
  late FakeScheduleRepository repo;
  late ScheduleTrashCubit cubit;

  setUp(() {
    repo = FakeScheduleRepository();
    cubit = ScheduleTrashCubit(
      SpyScheduleUseCase(repo),
      MutableClock(DateTime(2026, 11, 25, 10)),
    );
  });
  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);
  void trash(String id, DateTime at) => repo.stored.add(
    scheduleEvent(
      eventContent(title: id, start: DateTime(2026, 11, 3, 9)),
      id: id,
      deletedAt: at,
    ),
  );
  List<(String, int)> rows() => [
    for (final i in cubit.state.items) (i.event.id, i.daysLeft),
  ];

  test('최근에 지운 것부터, 남은 날과 함께', () async {
    trash('old', DateTime(2026, 10, 27, 10));
    trash('over', DateTime(2026, 10, 1));
    trash('new', DateTime(2026, 11, 25, 9));
    expect(cubit.state.loading, isTrue);
    await cubit.load();
    expect(cubit.state.loading, isFalse);
    expect(rows(), [('new', 30), ('old', 1), ('over', 0)]);
    expect(cubit.state.categories.keys, [kDefaultCategoryId]);
  });

  test('되살리면 목록에서 빠지고 일정으로 돌아온다', () async {
    trash('a', DateTime(2026, 11, 20));
    await cubit.load();
    expect(await cubit.restore('a'), isTrue);
    await settle();
    expect(rows(), isEmpty);
    expect(repo.stored.single.deletedAt, isNull);
  });

  test('영구 삭제', () async {
    trash('a', DateTime(2026, 11, 20));
    await cubit.load();
    expect(await cubit.deletePermanently('a'), isTrue);
    await settle();
    expect(rows(), isEmpty);
    expect(repo.stored, isEmpty);
  });

  test('쓰지 못하면 false, 목록은 그대로', () async {
    trash('a', DateTime(2026, 11, 20));
    await cubit.load();
    repo.writeFailure = Exception('io');
    expect(await cubit.restore('a'), isFalse);
    expect(await cubit.deletePermanently('a'), isFalse);
    expect(rows(), [('a', 25)]);
  });

  test('못 읽으면 failed, 다시 읽으면 풀린다', () async {
    repo.failure = Exception('io');
    await cubit.load();
    expect(cubit.state.failed, isTrue);
    repo.failure = null;
    await cubit.load();
    expect(cubit.state.failed, isFalse);
  });
}
