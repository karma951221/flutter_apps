import 'package:core/core.dart';

import '../entity/record_type.dart';

/// 이름이 겹치면 `recordTypeNameTaken`, 기록이 있는 유형을 지우면 `recordTypeInUse`.
abstract interface class RecordTypeRepository {
  /// 숨긴 유형까지, 보이는 순서대로.
  Stream<Result<List<RecordType>>> watchAll();
  Future<Result<List<RecordType>>> getAll();
  Future<Result<void>> insert(RecordType type);
  Future<Result<void>> update(RecordType type);
  Future<Result<void>> delete(String id);
}
