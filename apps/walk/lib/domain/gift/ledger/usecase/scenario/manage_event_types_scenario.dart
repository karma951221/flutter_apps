import 'package:core/core.dart';

import '../../entity/event_type.dart';
import '../../policy/ledger_validator.dart';
import '../../repository/ledger_repository.dart';

/// 행사 유형을 더하고 · 이름을 바꾸고 · 지운다. 기본 유형은 그대로 둔다.
class ManageEventTypesScenario {
  const ManageEventTypesScenario(this._repository, this._ids);

  final LedgerRepository _repository;
  final IdGenerator _ids;

  /// [shownNames] 는 기본 유형의 지금 언어 이름. DB 에는 한국어 이름만 있어 따로 받는다.
  Future<Result<EventType>> add(
    String name, {
    required List<String> shownNames,
  }) async {
    final List<EventType> types;
    switch (await _types()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        types = value;
    }
    final taken = [for (final t in types) t.name, ...shownNames];
    if (validateTypeName(name, taken) case final failure?) return Err(failure);

    final last = types.fold(-1, (m, t) => t.sortOrder > m ? t.sortOrder : m);
    final type = EventType(
      id: _ids.newId(),
      name: name.trim(),
      sortOrder: last + 1,
    );
    return switch (await _repository.insertType(type)) {
      Ok() => Ok(type),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<void>> rename(
    String id,
    String name, {
    required List<String> shownNames,
  }) async {
    final types = await _types();
    if (_changeFailure(id, types) case final failure?) return Err(failure);
    final taken = [
      for (final t in (types as Ok<List<EventType>>).value)
        if (t.id != id) t.name,
      ...shownNames,
    ];
    if (validateTypeName(name, taken) case final failure?) return Err(failure);
    return _repository.renameType(id, name.trim());
  }

  Future<Result<void>> delete(String id) async {
    if (_changeFailure(id, await _types()) case final failure?) {
      return Err(failure);
    }
    return _repository.deleteType(id);
  }

  Future<Result<List<EventType>>> _types() async =>
      switch (await _repository.get()) {
        Ok(:final value) => Ok(value.types),
        Err(:final failure) => Err(failure),
      };

  static Failure? _changeFailure(String id, Result<List<EventType>> types) {
    switch (types) {
      case Err(:final failure):
        return failure;
      case Ok(:final value):
        final type = value.where((t) => t.id == id).firstOrNull;
        if (type == null) {
          return const Failure.notFound(
            failureCode: FailureCode.targetNotFound,
          );
        }
        return type.isBuiltin
            ? const Failure.validation(
                failureCode: FailureCode.recordTypeBuiltin,
              )
            : null;
    }
  }
}
