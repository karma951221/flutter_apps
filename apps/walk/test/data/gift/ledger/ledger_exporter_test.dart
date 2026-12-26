import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/gift/ledger/ledger_exporter.dart';

void main() {
  late Directory cache;
  setUp(() => cache = Directory.systemTemp.createTempSync('gift_export_test'));
  tearDown(() => cache.deleteSync(recursive: true));

  test('gift_export 를 비우고 UTF-8 BOM 파일을 써서 넘긴다', () async {
    final old = File('${cache.path}/gift_export/old.csv')
      ..createSync(recursive: true);
    final other = File('${cache.path}/other.txt')..createSync();
    final shared = <(String, String)>[];
    final exporter = FileLedgerExporter(
      cache,
      (path, name) async => shared.add((path, name)),
    );

    final result = await exporter.share('\uFEFF날짜\r\n', '주고받기_20261225.csv');

    expect(result, isA<Ok<void>>());
    final (path, name) = shared.single;
    expect(name, '주고받기_20261225.csv');
    expect(path, '${cache.path}/gift_export/주고받기_20261225.csv');
    expect(File(path).readAsBytesSync(), [
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode('날짜\r\n'),
    ]);
    expect(old.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });

  test('공유가 던지면 Err', () async {
    final exporter = FileLedgerExporter(
      cache,
      (_, _) async => throw const FileSystemException('x'),
    );

    expect(await exporter.share('a', 'a.csv'), isA<Err<void>>());
  });
}
