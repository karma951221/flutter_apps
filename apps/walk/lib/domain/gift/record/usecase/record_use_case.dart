import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/direction.dart';
import '../entity/gift_record.dart';
import '../entity/record_draft.dart';
import '../entity/record_entry.dart';
import '../entity/record_type.dart';
import '../repository/record_repository.dart';
import '../repository/record_type_repository.dart';
import 'scenario/manage_record_types_scenario.dart';
import 'scenario/save_record_scenario.dart';

@lazySingleton
class RecordUseCase {
  RecordUseCase(this._records, this._types, IdGenerator ids, Clock clock)
    : _save = SaveRecordScenario(_records, _types, ids, clock),
      _manage = ManageRecordTypesScenario(_types, ids, clock);

  final RecordRepository _records;
  final RecordTypeRepository _types;
  final SaveRecordScenario _save;
  final ManageRecordTypesScenario _manage;

  Stream<Result<List<RecordEntry>>> watchEntries({
    String? personId,
    Direction? direction,
    String? typeId,
  }) => _records.watchEntries(
    personId: personId,
    direction: direction,
    typeId: typeId,
  );
  Future<Result<List<RecordEntry>>> getEntries() => _records.getEntries();
  Future<Result<GiftRecord?>> get(String id) => _records.findById(id);
  Future<Result<GiftRecord>> save(RecordDraft draft) => _save(draft);

  /// "선물했어요". 기록 추가와 아이디어 연결이 함께 되거나 함께 안 된다.
  Future<Result<GiftRecord>> saveFromIdea(String noteId, RecordDraft draft) =>
      _save(draft, ideaId: noteId);
  Future<Result<void>> delete(String id) => _records.delete(id);

  /// 숨긴 유형까지 준다. 고르기에서 거르는 것은 화면의 일이다.
  Stream<Result<List<RecordType>>> watchTypes() => _types.watchAll();
  Future<Result<List<RecordType>>> getTypes() => _types.getAll();
  Future<Result<RecordType>> addType(String name, {required bool isCash}) =>
      _manage.add(name, isCash: isCash);
  Future<Result<void>> renameType(String id, String name) =>
      _manage.rename(id, name);
  Future<Result<void>> setTypeHidden(String id, {required bool hidden}) =>
      _manage.setHidden(id, hidden: hidden);
  Future<Result<void>> deleteType(String id) => _manage.delete(id);
}
