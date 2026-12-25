import 'package:core/core.dart';

import '../../../common/text.dart';
import '../../entity/record_type.dart';
import '../../policy/record_validator.dart';
import '../../repository/record_type_repository.dart';

/// 기록 유형을 더하고 · 이름을 바꾸고 · 숨기고 · 지운다.
class ManageRecordTypesScenario {
  const ManageRecordTypesScenario(this._types, this._ids, this._clock);

  final RecordTypeRepository _types;
  final IdGenerator _ids;
  final Clock _clock;

  static Failure _invalid(FailureCode code) =>
      Failure.validation(failureCode: code);

  Future<Result<RecordType>> add(String name, {required bool isCash}) async {
    final all = await _types.getAll();
    if (all case Err(:final failure)) return Err(failure);
    final types = (all as Ok<List<RecordType>>).value;
    if (_nameFailure(name, types) case final failure?) return Err(failure);

    final last = types.fold(-1, (m, t) => t.sortOrder > m ? t.sortOrder : m);
    final type = RecordType(
      id: _ids.newId(),
      name: name.trim(),
      isCash: isCash,
      sortOrder: last + 1,
    );
    return switch (await _types.insert(type)) {
      Ok() => Ok(type),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<void>> rename(String id, String name) =>
      _change(id, (type, types) {
        if (type.isBuiltin) return Err(_invalid(FailureCode.recordTypeBuiltin));
        final others = [
          for (final t in types)
            if (t.id != id) t,
        ];
        if (_nameFailure(name, others) case final failure?) return Err(failure);
        return Ok(() => _types.update(type.copyWith(name: name.trim())));
      });

  Future<Result<void>> setHidden(String id, {required bool hidden}) =>
      _change(id, (type, types) {
        if (hidden && _isLastVisible(type, types)) {
          return Err(_invalid(FailureCode.recordTypeLastVisible));
        }
        return Ok(
          () => _types.update(
            type.copyWith(
              hiddenAt: hidden ? type.hiddenAt ?? _clock.now() : null,
            ),
          ),
        );
      });

  Future<Result<void>> delete(String id) => _change(id, (type, types) {
    if (type.isBuiltin) return Err(_invalid(FailureCode.recordTypeBuiltin));
    if (_isLastVisible(type, types)) {
      return Err(_invalid(FailureCode.recordTypeLastVisible));
    }
    return Ok(() => _types.delete(id));
  });

  Future<Result<void>> _change(
    String id,
    Result<Future<Result<void>> Function()> Function(
      RecordType type,
      List<RecordType> types,
    )
    plan,
  ) async {
    final all = await _types.getAll();
    if (all case Err(:final failure)) return Err(failure);
    final types = (all as Ok<List<RecordType>>).value;
    final type = types.where((t) => t.id == id).firstOrNull;
    if (type == null) {
      return const Err(
        Failure.notFound(failureCode: FailureCode.targetNotFound),
      );
    }
    return switch (plan(type, types)) {
      Ok(:final value) => value(),
      Err(:final failure) => Err(failure),
    };
  }

  static bool _isLastVisible(RecordType type, List<RecordType> types) =>
      !type.isHidden && types.where((t) => !t.isHidden).length == 1;

  static Failure? _nameFailure(String raw, List<RecordType> others) {
    final name = raw.trim();
    final length = textLength(name);
    if (length < 1 || length > RecordLimits.typeName) {
      return _invalid(FailureCode.recordTypeNameLength);
    }
    if (others.any((t) => t.name == name)) {
      return _invalid(FailureCode.recordTypeNameTaken);
    }
    return null;
  }
}
