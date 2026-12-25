import 'package:core/core.dart';

import '../entity/direction.dart';
import '../entity/gift_record.dart';
import '../entity/record_entry.dart';

/// 목록은 날짜가 늦은 것부터, 같은 날이면 나중에 적은 것부터.
abstract interface class RecordRepository {
  Stream<Result<List<RecordEntry>>> watchEntries({
    String? personId,
    Direction? direction,
    String? typeId,
  });
  Future<Result<List<RecordEntry>>> getEntries();
  Future<Result<GiftRecord?>> findById(String id);
  Future<Result<void>> insert(GiftRecord record);

  /// 기록을 넣고 아이디어를 잇는다. 그 사람의 아직 잇지 않은 아이디어가 아니면
  /// 둘 다 하지 않고 `targetNotFound`.
  Future<Result<void>> insertFromIdea(GiftRecord record, String noteId);
  Future<Result<void>> update(GiftRecord record);
  Future<Result<void>> delete(String id);
}
