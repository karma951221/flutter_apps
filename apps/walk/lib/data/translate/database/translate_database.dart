import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'translate_database.g.dart';

/// 번역 기록 DB(`translate.sqlite`, 설계 §7). 기능별 DB — 다른 기능과 따로 연다.
@DriftDatabase(tables: [Translations, TranslationLines])
class TranslateDatabase extends _$TranslateDatabase {
  TranslateDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());
}

QueryExecutor openTranslateDatabase() => driftDatabase(name: 'translate');
