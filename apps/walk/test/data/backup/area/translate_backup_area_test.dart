import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/backup/area/translate_backup_area.dart';
import 'package:walk/data/translate/database/translate_database.dart';
import 'package:walk/data/translate/drift_translation_repository.dart';
import 'package:walk/data/translate/prefs_translate_settings.dart';
import 'package:walk/domain/backup/backup_area_id.dart';
import 'package:walk/domain/backup/backup_failure.dart';
import 'package:walk/domain/translate/translation.dart';

Future<BackupFailure?> _failureOf(Future<void> Function() body) async {
  try {
    await body();
  } on BackupException catch (e) {
    return e.failure;
  }
  return null;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late Directory docsA;
  late Directory docsB;
  late TranslateDatabase dbA;
  late TranslateDatabase dbB;
  late SharedPreferences prefs;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('translate_backup_area_test');
    docsA = Directory('${tmp.path}/a')..createSync();
    docsB = Directory('${tmp.path}/b')..createSync();
    dbA = TranslateDatabase(NativeDatabase.memory());
    dbB = TranslateDatabase(NativeDatabase.memory());
    SharedPreferences.setMockInitialValues({
      PrefsTranslateSettings.targetKey: 'ja',
      PrefsTranslateSettings.readingKey: false,
      PrefsTranslateSettings.vendorKey: 'anthropic',
    });
    prefs = await SharedPreferences.getInstance();
  });

  tearDown(() async {
    await dbA.close();
    await dbB.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> seed(TranslateDatabase db, Directory docs, String id) async {
    final photos = Directory('${docs.path}/translate')..createSync();
    File('${photos.path}/$id.jpg').writeAsBytesSync([1, 2, 3]);
    final repo = DriftTranslationRepository(db);
    await repo.create(
      Translation(
        id: id,
        createdAt: DateTime.utc(2026, 12, 18),
        photoPath: '${photos.path}/$id.jpg',
        rect: TranslateRect.full,
        targetLang: 'ko',
        model: 'claude-haiku-5-5',
        status: TranslationStatus.streaming,
      ),
    );
    await repo.addLine(
      id,
      0,
      const TranslationLine.item(orig: '牛肉麵', tr: '우육면', price: '180'),
    );
    await repo.finish(id, TranslationStatus.done);
  }

  test('내보낸 것을 다른 기기 폴더로 복원 — 사진 경로를 지금 폴더로 고친다', () async {
    await seed(dbA, docsA, 't1');
    final area = TranslateBackupArea(dbA, prefs, docsA);
    expect(area.id, BackupAreaId.translate);
    expect(await area.counts(), {'translations': 1});

    final root = Directory('${tmp.path}/root')..createSync();
    expect(await area.export(root), {'translations': 1});
    expect(File('${root.path}/translate/photos/t1.jpg').existsSync(), isTrue);
    // 동의(벤더)는 담지 않는다.
    final settings =
        jsonDecode(
              File('${root.path}/translate/settings.json').readAsStringSync(),
            )
            as Map<String, Object?>;
    expect(settings.toString(), isNot(contains('anthropic')));

    await prefs.clear();
    final restore = TranslateBackupArea(dbB, prefs, docsB);
    await restore.validate(root);
    await restore.replace(root);

    final t = (await DriftTranslationRepository(dbB).get('t1'))!;
    expect(t.photoPath, '${docsB.path}/translate/t1.jpg');
    expect(File(t.photoPath).existsSync(), isTrue);
    expect(t.items.single.tr, '우육면');
    expect(t.status, TranslationStatus.done);
    expect(prefs.getString(PrefsTranslateSettings.targetKey), 'ja');
    expect(prefs.getBool(PrefsTranslateSettings.readingKey), isFalse);
    expect(prefs.getString(PrefsTranslateSettings.vendorKey), isNull);
  });

  test('복원은 지금 번역 · 사진을 바꿔 넣는다', () async {
    await seed(dbA, docsA, 't1');
    await seed(dbB, docsB, 'old');
    final root = Directory('${tmp.path}/root')..createSync();
    await TranslateBackupArea(dbA, prefs, docsA).export(root);

    await TranslateBackupArea(dbB, prefs, docsB).replace(root);
    final repo = DriftTranslationRepository(dbB);
    expect(await repo.get('old'), isNull);
    expect(await repo.get('t1'), isNotNull);
    expect(File('${docsB.path}/translate/old.jpg').existsSync(), isFalse);
  });

  test('줄이 없는 번역을 가리키거나 사진 이름이 id 와 다르면 integrity', () async {
    await seed(dbA, docsA, 't1');
    final root = Directory('${tmp.path}/root')..createSync();
    await TranslateBackupArea(dbA, prefs, docsA).export(root);
    final file = File('${root.path}/translate/data.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;

    final lines = (data['translation_lines']! as List)
        .cast<Map<String, Object?>>();
    lines.first['translation_id'] = 'nope';
    file.writeAsStringSync(jsonEncode(data));
    final area = TranslateBackupArea(dbB, prefs, docsB);
    expect(
      await _failureOf(() => area.validate(root)),
      BackupFailure.integrity,
    );

    lines.first['translation_id'] = 't1';
    (data['translations']! as List)
            .cast<Map<String, Object?>>()
            .first['photo_path'] =
        '/x/../../etc/passwd';
    file.writeAsStringSync(jsonEncode(data));
    expect(
      await _failureOf(() => area.validate(root)),
      BackupFailure.integrity,
    );
  });
}
