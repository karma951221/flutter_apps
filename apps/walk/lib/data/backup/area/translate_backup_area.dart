import 'dart:io';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/backup/backup_area_id.dart';
import '../../../domain/backup/backup_area_source.dart';
import '../../../domain/backup/backup_failure.dart';
import '../../../domain/backup/restore_notice.dart';
import '../../../domain/translate/translation.dart';
import '../../translate/database/translate_database.dart';
import '../../translate/prefs_translate_settings.dart';
import 'area_io.dart';
import 'dir_swap.dart';
import 'drift_rows.dart';
import 'prefs_snapshot.dart';

const _dataFile = 'data.json';
const _settingsFile = 'settings.json';
const _photos = 'photos';

/// JSON 으로 옮긴 번역 한 줄의 대략 크기(원문 · 번역 · 설명).
const _bytesPerLine = 300;

/// 번역 설정 prefs — 사진 전송 동의(벤더)는 담지 않는다. 기기를 옮기면 처음 번역할 때 다시 묻는다.
const _prefKeys = {
  PrefsTranslateSettings.targetKey,
  PrefsTranslateSettings.accurateKey,
  PrefsTranslateSettings.readingKey,
  PrefsTranslateSettings.dataSaverKey,
};

/// 번역 영역(D9, 2026-12-18). `translate/data.json`(번역 · 줄 행) · `translate/photos/`(사진 사본) ·
/// `translate/settings.json`(설정 prefs)을 쓴다.
///
/// 행의 `photo_path` 는 기기의 절대 경로라, 복원할 때 지금 기기의 사진 폴더(`<문서>/translate/`) 기준으로
/// 고쳐 넣는다. 사진 파일 이름은 늘 `<id>.jpg` 다.
class TranslateBackupArea implements BackupAreaSource {
  TranslateBackupArea(this._db, this._prefs, Directory docs)
    : _currentPhotos = Directory('${docs.path}/translate');

  final TranslateDatabase _db;
  final SharedPreferences _prefs;

  /// `FileTranslatePhotoStore` 의 폴더.
  final Directory _currentPhotos;

  /// 지울 때는 줄부터, 넣을 때는 반대로.
  List<TableInfo<Table, dynamic>> get _deleteOrder => [
    _db.translationLines,
    _db.translations,
  ];

  Directory _areaDir(Directory root) => Directory('${root.path}/${id.name}');

  @override
  BackupAreaId get id => BackupAreaId.translate;

  @override
  Map<String, int> get schema => {'translate': _db.schemaVersion};

  @override
  Future<Map<String, int>> counts() async => {
    'translations': await countRows(_db, _db.translations),
  };

  @override
  Future<int> estimatedBytes() async {
    var total = await countRows(_db, _db.translationLines) * _bytesPerLine;
    if (await _currentPhotos.exists()) {
      await for (final f in _currentPhotos.list()) {
        if (f is File) total += await f.length();
      }
    }
    return total;
  }

  @override
  Future<Map<String, int>> export(Directory root) async {
    final out = _areaDir(root);
    await createFilesFolder(Directory('${out.path}/$_photos'));
    try {
      await _prefs.reload();
    } on Object {
      // 다시 읽지 못하면 가진 사본으로 쓴다.
    }
    final data = await dumpTables(_db, _deleteOrder.reversed);
    await writeAreaJson(out, _dataFile, data);
    if (await _currentPhotos.exists()) {
      await for (final f in _currentPhotos.list()) {
        if (f is! File) continue;
        await f.copy('${out.path}/$_photos/${_basename(f.path)}');
      }
    }
    await writeAreaJson(out, _settingsFile, await dumpPrefs(_prefs, _prefKeys));
    return {'translations': data[_db.translations.actualTableName]!.length};
  }

  /// 줄이 가리키는 번역이 있고, 사진 이름이 `<id>.jpg` 이고, 상태 이름을 읽을 수 있는지.
  @override
  Future<void> validate(Directory root) async {
    final data = await _readData(root);
    _check(data);
    await readPrefsSnapshot(_areaDir(root), _settingsFile, _prefKeys);
  }

  @override
  Future<void> replace(Directory root) async {
    final data = await _readData(root);
    _check(data);
    final prefs = await readPrefsSnapshot(
      _areaDir(root),
      _settingsFile,
      _prefKeys,
    );
    final rows = [
      for (final r in data[_db.translations.actualTableName]!)
        {
          ...r,
          'photo_path':
              '${_currentPhotos.path}/${_basename(r['photo_path']! as String)}',
        },
    ];
    final incoming = Directory('${_areaDir(root).path}/$_photos');
    await replaceFilesFolder(_currentPhotos, incoming, () async {
      await _db.transaction(() async {
        for (final t in _deleteOrder) {
          await deleteAllRows(_db, t);
        }
        await insertRows(_db, _db.translations, rows);
        await insertRows(
          _db,
          _db.translationLines,
          data[_db.translationLines.actualTableName]!,
        );
      });
    });
    await restorePrefs(_prefs, _prefKeys, prefs);
    // 받던 중(streaming)으로 남은 행은 다음 시작의 `Translator.settleInterrupted` 가 정리한다.
  }

  @override
  Future<Set<RestoreNotice>> afterRestore() async => const {};

  Future<TableRows> _readData(Directory root) =>
      readTableRows(_areaDir(root), _dataFile, _deleteOrder);

  void _check(TableRows data) {
    void check(bool ok) {
      if (!ok) throw const BackupException(BackupFailure.integrity);
    }

    final statuses = TranslationStatus.values.map((s) => s.name).toSet();
    final ids = <Object?>{};
    for (final r in data[_db.translations.actualTableName]!) {
      final id = r['id'];
      final path = r['photo_path'];
      check(id is String && id.isNotEmpty);
      check(path is String && _basename(path) == '$id.jpg');
      check(statuses.contains(r['status']));
      ids.add(id);
    }
    for (final l in data[_db.translationLines.actualTableName]!) {
      check(ids.contains(l['translation_id']));
      check(const {'item', 'text', 'section'}.contains(l['type']));
    }
  }

  static String _basename(String path) {
    final i = path.lastIndexOf('/');
    return i < 0 ? path : path.substring(i + 1);
  }
}
