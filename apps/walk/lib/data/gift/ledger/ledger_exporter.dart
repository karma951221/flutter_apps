import 'dart:io';

import 'package:core/core.dart';
import 'package:path/path.dart' as p;

import '../../../domain/gift/ledger/export/ledger_csv.dart';

/// 캐시의 `gift_export/` 에 파일을 만들어 [_share] 로 넘긴다.
///
/// 이름 · 전화번호가 든 사본이 쌓이지 않게 내보낼 때마다 폴더를 비운다. 받는 앱이 언제
/// 다 읽는지는 알 수 없어 넘긴 직후에는 지우지 않는다.
class FileLedgerExporter implements LedgerExporter {
  FileLedgerExporter(this._cache, this._share);

  final Directory _cache;

  /// 공유 시트. 화면 계층의 것이라 DI 에서 받는다.
  final Future<void> Function(String path, String name) _share;

  @override
  Future<Result<void>> share(String csv, String fileName) async {
    try {
      final folder = Directory(p.join(_cache.path, 'gift_export'));
      if (await folder.exists()) await folder.delete(recursive: true);
      await folder.create(recursive: true);
      final file = File(p.join(folder.path, fileName));
      await file.writeAsString(csv, flush: true);
      await _share(file.path, fileName);
      return const Ok(null);
    } catch (error) {
      return Err(Failure.unknown(message: error.toString()));
    }
  }
}
