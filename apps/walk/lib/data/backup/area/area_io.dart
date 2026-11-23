import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../../domain/backup/backup_failure.dart';
import 'drift_rows.dart';

/// 행 목록을 테이블 이름별로 묶은 것. `data.json` 같은 영역 파일의 모양이다.
typedef TableRows = Map<String, List<Map<String, Object?>>>;

/// `dir/name` 에 [json] 을 쓴다.
Future<void> writeAreaJson(Directory dir, String name, Object? json) =>
    File('${dir.path}/$name').writeAsString(jsonEncode(json));

/// `dir/name` 의 JSON 객체를 읽는다. 없거나 깨졌거나 객체가 아니면 integrity.
/// [optional] 이면 없는 파일을 빈 객체로 본다.
Future<Map<String, Object?>> readAreaJson(
  Directory dir,
  String name, {
  bool optional = false,
}) async {
  final file = File('${dir.path}/$name');
  if (optional && !await file.exists()) return const {};
  try {
    return jsonDecode(await file.readAsString()) as Map<String, Object?>;
  } catch (_) {
    throw const BackupException(BackupFailure.integrity);
  }
}

/// [tables] 의 모든 행을 한 트랜잭션에서 읽어 테이블 이름별로 돌려준다.
Future<TableRows> dumpTables(
  GeneratedDatabase db,
  Iterable<TableInfo<Table, dynamic>> tables,
) => db.transaction(
  () async => {
    for (final t in tables) t.actualTableName: await dumpTable(db, t),
  },
);

/// `dir/name` 을 [tables] 의 이름 → 행 목록으로 읽는다. 파일이 없거나 테이블이 빠졌거나
/// 행 모양이 다르면 integrity. [optional] 테이블은 빠져 있으면 빈 목록이다(옛 백업).
Future<TableRows> readTableRows(
  Directory dir,
  String name,
  Iterable<TableInfo<Table, dynamic>> tables, {
  Set<String> optional = const {},
}) async {
  final json = await readAreaJson(dir, name);
  try {
    return {
      for (final t in tables)
        t.actualTableName: [
          for (final row
              in (json[t.actualTableName] ??
                      (optional.contains(t.actualTableName)
                          ? const <Object?>[]
                          : null))!
                  as List<Object?>)
            row! as Map<String, Object?>,
        ],
    };
  } catch (_) {
    throw const BackupException(BackupFailure.integrity);
  }
}

/// [table] 의 행 수.
Future<int> countRows(
  GeneratedDatabase db,
  TableInfo<Table, dynamic> table,
) async {
  final row = await db
      .customSelect(
        'SELECT COUNT(*) AS c FROM "${table.actualTableName}"',
        readsFrom: {table},
      )
      .getSingle();
  return row.read<int>('c');
}

/// 행에 적힌 파일 경로가 영역 폴더 안의 상대 경로인가 — 절대 경로이거나 `..` 조각이 있으면
/// 아니다(조작한 백업이 앱의 다른 파일을 가리키지 못하게). null 은 경로 없음이라 괜찮다.
bool isContainedRelativePath(Object? path) {
  if (path == null) return true;
  if (path is! String || path.isEmpty) return false;
  if (path.startsWith('/') || path.startsWith(r'\')) return false;
  return !path.split(RegExp(r'[/\\]')).contains('..');
}
