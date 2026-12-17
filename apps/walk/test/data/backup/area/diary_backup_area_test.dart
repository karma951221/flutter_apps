import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/backup/area/diary_backup_area.dart';
import 'package:walk/data/backup/area/drift_rows.dart';
import 'package:walk/data/diary/database/diary_database.dart';
import 'package:walk/domain/backup/backup_area_id.dart';
import 'package:walk/domain/backup/backup_failure.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';
import 'package:walk/domain/diary/entity/story.dart';

import '../../../support/diary_fixtures.dart';

const _diaryPrefs = {
  'walk.diary.trashRetention': 'day30',
  'walk.diary.draft.style': 'polite',
  'walk.diary.draft.includePhotos': true,
  // 기본(켬)과 다른 값이어야 되살리기가 확인된다.
  'walk.diary.draft.autoTags': false,
  'walk.diary.autoLocation': false,
};

Future<Map<String, List<Map<String, Object?>>>> _dumpAll(
  DiaryDatabase db,
) async => {
  for (final t in db.allTables) t.actualTableName: await dumpTable(db, t),
};

void _writeFile(Directory dir, String relative, List<int> bytes) =>
    File('${dir.path}/$relative')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);

Future<BackupFailure?> _failureOf(Future<void> Function() body) async {
  try {
    await body();
  } on BackupException catch (e) {
    return e.failure;
  }
  return null;
}

void main() {
  // 기기 A · B 두 메모리 DB 를 같이 연다(실행기는 서로 다르다).
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory tmp;
  late Directory rootA; // 기기 A 의 일기 폴더
  late Directory rootB; // 기기 B 의 일기 폴더
  late Directory staging; // 백업 작업 폴더
  late DiaryHarness a;
  late DiaryHarness b;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('diary_backup_area_test');
    rootA = Directory('${tmp.path}/a/diary')..createSync(recursive: true);
    rootB = Directory('${tmp.path}/b/diary')..createSync(recursive: true);
    staging = Directory('${tmp.path}/staging')..createSync();
    a = DiaryHarness();
    b = DiaryHarness(now: DateTime(2026, 11, 16));
  });

  tearDown(() async {
    await a.close();
    await b.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> seedA() async {
    final story = okValue(
      await a.repository.createStory(
        title: '여름 여행',
        startedAt: DateTime(2026, 7, 1),
      ),
    );
    okValue(
      await a.repository.createEntry(
        entryDraft(
          storyId: story.id,
          body: '바다',
          location: const EntryLocation(placeName: '해변', lat: 37.5, lng: 127),
          media: [photoMedia('p1'), videoMedia('v1')],
          tags: ['여행', '바다'],
        ),
      ),
    );
    final trashed = okValue(
      await a.repository.createEntry(
        entryDraft(body: '지울 기록', media: [photoMedia('p2')], tags: ['여행']),
      ),
    );
    await a.trashDirectly(trashed.id);
    _writeFile(rootA, 'media/p1.jpg', [1, 2, 3]);
    _writeFile(rootA, 'media/v1.mp4', List.filled(64, 7));
    _writeFile(rootA, 'media/v1.thumb.jpg', [9, 9]);
    _writeFile(rootA, 'media/p2.jpg', [4, 5]);
  }

  test('round trip: A export → B replace → all six tables row-equal and '
      'media bytes equal', () async {
    SharedPreferences.setMockInitialValues(_diaryPrefs);
    final prefsA = await SharedPreferences.getInstance();
    await seedA();
    final areaA = DiaryBackupArea(a.db, rootA, prefsA);

    final counts = await areaA.export(staging);
    expect(counts, {'entries': 2, 'media': 3});
    expect(await areaA.counts(), counts);

    SharedPreferences.setMockInitialValues({'other.key': 1});
    final prefsB = await SharedPreferences.getInstance();
    _writeFile(rootB, 'media/b-only.jpg', [0]);
    final areaB = DiaryBackupArea(b.db, rootB, prefsB);
    await areaB.validate(staging);
    await areaB.replace(staging);

    final dumpA = await _dumpAll(a.db);
    expect(dumpA['entries'], hasLength(2));
    expect(dumpA['media'], hasLength(3));
    expect(dumpA['entry_tags'], hasLength(3));
    expect(await _dumpAll(b.db), dumpA);

    for (final name in ['p1.jpg', 'v1.mp4', 'v1.thumb.jpg', 'p2.jpg']) {
      expect(
        File('${rootB.path}/media/$name').readAsBytesSync(),
        File('${rootA.path}/media/$name').readAsBytesSync(),
        reason: name,
      );
    }
    expect(File('${rootB.path}/media/b-only.jpg').existsSync(), isFalse);
    expect(Directory('${rootB.path}/media.old').existsSync(), isFalse);

    for (final e in _diaryPrefs.entries) {
      expect(prefsB.get(e.key), e.value, reason: e.key);
    }
    expect(prefsB.get('other.key'), 1);
  });

  test('replace into empty device keeps daily story', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    // 기본 스토리 행이 빠진 백업(예: 손으로 고친 파일)
    _writeFile(
      staging,
      'diary/data.json',
      utf8.encode(
        jsonEncode({
          'stories': <Object>[],
          'places': <Object>[],
          'tags': <Object>[],
          'entries': <Object>[],
          'media': <Object>[],
          'entry_tags': <Object>[],
        }),
      ),
    );
    // 내보내기는 미디어가 없어도 폴더를 만든다.
    Directory('${staging.path}/diary/media').createSync(recursive: true);
    final area = DiaryBackupArea(b.db, rootB, prefs);

    await area.validate(staging);
    // 처음 연 때와 다른 시각이어야 다시 만든 행인지 가려진다.
    b.clock.advance(const Duration(days: 3));
    await area.replace(staging);

    final stories = await b.db.select(b.db.stories).get();
    expect(stories.map((s) => s.id), [Story.dailyId]);
    // 기본 스토리 시각은 DB 시계를 따른다.
    expect(stories.single.startedAt, b.clock.now());
    expect(stories.single.createdAt, b.clock.now());
    expect(Directory('${rootB.path}/media').existsSync(), isTrue);
  });

  test('replace removes diary prefs the backup does not have', () async {
    SharedPreferences.setMockInitialValues({});
    final empty = await SharedPreferences.getInstance();
    await DiaryBackupArea(a.db, rootA, empty).export(staging);

    SharedPreferences.setMockInitialValues(_diaryPrefs);
    final prefsB = await SharedPreferences.getInstance();
    await DiaryBackupArea(b.db, rootB, prefsB).replace(staging);

    for (final key in _diaryPrefs.keys) {
      expect(prefsB.containsKey(key), isFalse, reason: key);
    }
  });

  test('자동 스토리 표시(auto_created, 스키마 2)는 오가고, 스키마 1 백업은 자동 아님으로 들어온다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    a.clock.value = DateTime(2026, 10, 10, 18);
    final ids = [
      for (final hour in [11, 13])
        okValue(
          await a.repository.createEntry(
            entryDraft(occurredAt: DateTime(2026, 10, 10, hour)),
          ),
        ).id,
    ];
    final auto = okValue(
      await a.repository.bundleEntries(title: '나들이', entryIds: ids),
    ).story;
    await DiaryBackupArea(a.db, rootA, prefs).export(staging);
    final areaB = DiaryBackupArea(b.db, rootB, prefs);

    await areaB.validate(staging);
    await areaB.replace(staging);
    var stories = await b.repository.watchStories().first;
    expect(stories.singleWhere((s) => s.id == auto.id).autoCreated, isTrue);

    // 스키마 1 백업 — stories 행에 auto_created 키가 없다.
    final file = File('${staging.path}/diary/data.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final row in data['stories'] as List) {
      (row as Map<String, dynamic>).remove('auto_created');
    }
    file.writeAsStringSync(jsonEncode(data));
    Directory('${staging.path}/diary/media').createSync(recursive: true);

    await areaB.validate(staging);
    await areaB.replace(staging);
    stories = await b.repository.watchStories().first;
    expect(stories.map((s) => s.id), contains(auto.id));
    expect(stories.every((s) => !s.autoCreated), isTrue);
  });

  test(
    '장소 묶음(spots · spot_id · address_detail, 스키마 3)은 오가고, 스키마 2 백업은 묶음 없이 들어와 '
    '다시 묶기를 연다',
    () async {
      SharedPreferences.setMockInitialValues({
        'walk.diary.spotsBackfilled': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final entry = okValue(
        await a.repository.createEntry(
          entryDraft(
            location: const EntryLocation(
              placeName: '서울숲',
              addressDetail: '성동구 뚝섬로 273',
              lat: 37.5444,
              lng: 127.0374,
            ),
          ),
        ),
      );
      await DiaryBackupArea(a.db, rootA, prefs).export(staging);
      final areaB = DiaryBackupArea(b.db, rootB, prefs);

      await areaB.validate(staging);
      await areaB.replace(staging);
      final restored = okValue(await b.repository.entry(entry.id));
      expect(restored.location, entry.location);
      expect(await b.repository.spots(), await a.repository.spots());
      expect(prefs.getBool('walk.diary.spotsBackfilled'), isTrue);

      // 스키마 2 백업 — spots 표가 없고 기록 행에 spot_id · address_detail 키가 없다.
      final file = File('${staging.path}/diary/data.json');
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      data.remove('spots');
      for (final row in data['entries'] as List) {
        (row as Map<String, dynamic>)
          ..remove('spot_id')
          ..remove('address_detail');
      }
      file.writeAsStringSync(jsonEncode(data));
      Directory('${staging.path}/diary/media').createSync(recursive: true);

      await areaB.validate(staging);
      await areaB.replace(staging);
      final legacy = okValue(await b.repository.entry(entry.id));
      expect(legacy.location?.spotId, isNull);
      expect(legacy.location?.placeName, '서울숲');
      expect(await b.repository.spots(), isEmpty);
      expect(prefs.containsKey('walk.diary.spotsBackfilled'), isFalse);
      expect(await b.repository.backfillSpots(), 1);
    },
  );

  test('validate rejects entry pointing to missing spot', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    okValue(
      await a.repository.createEntry(
        entryDraft(location: const EntryLocation(lat: 37.5, lng: 127)),
      ),
    );
    await DiaryBackupArea(a.db, rootA, prefs).export(staging);
    final file = File('${staging.path}/diary/data.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    data['spots'] = <Object?>[];
    file.writeAsStringSync(jsonEncode(data));

    expect(
      await _failureOf(
        () => DiaryBackupArea(b.db, rootB, prefs).validate(staging),
      ),
      BackupFailure.integrity,
    );
  });

  group('validate', () {
    late DiaryBackupArea areaB;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await seedA();
      await DiaryBackupArea(a.db, rootA, prefs).export(staging);
      areaB = DiaryBackupArea(b.db, rootB, prefs);
    });

    Map<String, dynamic> readData() =>
        jsonDecode(File('${staging.path}/diary/data.json').readAsStringSync())
            as Map<String, dynamic>;

    void writeData(Map<String, dynamic> data) => File(
      '${staging.path}/diary/data.json',
    ).writeAsStringSync(jsonEncode(data));

    test('accepts a fresh export', () async {
      expect(await _failureOf(() => areaB.validate(staging)), isNull);
    });

    test('rejects entry pointing to missing story', () async {
      final data = readData();
      (data['entries'] as List).first['story_id'] = 'nope';
      writeData(data);

      expect(
        await _failureOf(() => areaB.validate(staging)),
        BackupFailure.integrity,
      );
    });

    test('rejects media pointing to missing entry', () async {
      final data = readData();
      (data['media'] as List).first['entry_id'] = 'nope';
      writeData(data);

      expect(
        await _failureOf(() => areaB.validate(staging)),
        BackupFailure.integrity,
      );
    });

    for (final (column, path) in [
      ('path', '/data/user/0/other/secret.jpg'),
      ('path', 'media/../../shared_prefs/x.xml'),
      ('thumb_path', '/abs/thumb.jpg'),
      ('thumb_path', '../thumb.jpg'),
    ]) {
      test('rejects media $column "$path"', () async {
        final data = readData();
        (data['media'] as List).first[column] = path;
        writeData(data);

        expect(
          await _failureOf(() => areaB.validate(staging)),
          BackupFailure.integrity,
        );
      });
    }

    test('rejects entry tag pointing to missing tag', () async {
      final data = readData();
      (data['entry_tags'] as List).first['tag_id'] = 'nope';
      writeData(data);

      expect(
        await _failureOf(() => areaB.validate(staging)),
        BackupFailure.integrity,
      );
    });

    test('rejects missing or malformed data.json', () async {
      File('${staging.path}/diary/data.json').writeAsStringSync('{oops');
      expect(
        await _failureOf(() => areaB.validate(staging)),
        BackupFailure.integrity,
      );

      File('${staging.path}/diary/data.json').deleteSync();
      expect(
        await _failureOf(() => areaB.validate(staging)),
        BackupFailure.integrity,
      );
    });
  });

  test('replace again after the media folder was moved keeps the media '
      '(crash after the move, replayed at startup)', () async {
    SharedPreferences.setMockInitialValues(_diaryPrefs);
    final prefs = await SharedPreferences.getInstance();
    await seedA();
    await DiaryBackupArea(a.db, rootA, prefs).export(staging);
    final areaB = DiaryBackupArea(b.db, rootB, prefs);
    await areaB.replace(staging);
    expect(Directory('${staging.path}/diary/media').existsSync(), isFalse);

    await areaB.replace(staging);

    expect(File('${rootB.path}/media/p1.jpg').readAsBytesSync(), [1, 2, 3]);
    expect(File('${rootB.path}/media/v1.mp4').existsSync(), isTrue);
    expect(await _dumpAll(b.db), await _dumpAll(a.db));
  });

  test('export skips diary/tmp/', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    _writeFile(rootA, 'tmp/draft.jpg', [1]);
    _writeFile(rootA, 'media/p1.jpg', [2]);

    await DiaryBackupArea(a.db, rootA, prefs).export(staging);

    expect(File('${staging.path}/diary/media/p1.jpg').existsSync(), isTrue);
    expect(Directory('${staging.path}/diary/tmp').existsSync(), isFalse);
    expect(File('${staging.path}/diary/data.json').existsSync(), isTrue);
    expect(File('${staging.path}/diary/prefs.json').existsSync(), isTrue);
  });

  test('id, schema and estimatedBytes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final area = DiaryBackupArea(a.db, rootA, prefs);
    expect(await area.estimatedBytes(), 0);

    _writeFile(rootA, 'media/p1.jpg', List.filled(100, 1));
    _writeFile(rootA, 'tmp/x.jpg', List.filled(1000, 1));

    expect(area.id, BackupAreaId.diary);
    expect(area.schema, {'diary': 3});
    expect(await area.estimatedBytes(), greaterThanOrEqualTo(100));
    expect(await area.estimatedBytes(), lessThan(1000));
  });
}
