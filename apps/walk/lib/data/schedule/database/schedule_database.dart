import 'package:drift/drift.dart';

import '../../../domain/schedule/entity/event_category.dart';
import 'tables.dart';

part 'schedule_database.g.dart';

@DriftDatabase(tables: [Categories, Events, Exceptions, Todos])
class ScheduleDatabase extends _$ScheduleDatabase {
  ScheduleDatabase(super.executor);

  /// 2: 할 일(`todos`, 2026-12-06).
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(todos);
    },
    beforeOpen: (details) => ensureDefaultCategory(),
  );

  /// 기본 분류가 없으면 만든다. 열 때와 백업 복원 뒤에 부른다.
  ///
  /// 메인 · 헤드리스 엔진이 없던 DB 를 함께 처음 열면 다른 쪽이 먼저 만들었을 수 있다.
  Future<void> ensureDefaultCategory() async {
    final has = await (select(
      categories,
    )..where((c) => c.id.equals(kDefaultCategoryId))).getSingleOrNull();
    if (has != null) return;
    await into(categories).insert(
      CategoriesCompanion.insert(
        id: kDefaultCategoryId,
        name: '',
        color: 0,
        sort: 0,
        isDefault: const Value(true),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }
}
