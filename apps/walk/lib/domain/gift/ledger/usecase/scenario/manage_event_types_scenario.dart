import 'package:core/core.dart';

import '../../entity/event_type.dart';
import '../../entity/ledger.dart';
import '../../policy/ledger_validator.dart';
import '../../repository/ledger_repository.dart';

/// 행사 유형을 더하고 · 이름을 바꾸고 · 지운다. 기본 유형도 지울 수 있지만 이름은 바꾸지 않는다
/// (화면 언어에 따라 바뀌는 이름이다).
class ManageEventTypesScenario {
  const ManageEventTypesScenario(this._repository, this._ids);

  final LedgerRepository _repository;
  final IdGenerator _ids;

  /// [shownNames] 는 기본 유형([BuiltinEventTypes.seeds]) 순서대로의 지금 언어 이름.
  ///
  /// 지운 기본 유형의 이름을 다시 적으면 그 기본 유형으로 되살린다 — 해마다 오는지 · 주인이
  /// 없는지를 id 로 알기 때문이다.
  Future<Result<EventType>> add(
    String name, {
    required List<String> shownNames,
  }) async {
    final Ledger ledger;
    switch (await _repository.get()) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        ledger = value;
    }
    final types = ledger.types;
    if (validateTypeName(name, _taken(types, shownNames)) case final failure?) {
      return Err(failure);
    }
    final trimmed = name.trim();
    final preset = _missingPresets(types, shownNames)
        .where((p) => p.names.contains(trimmed.toLowerCase()))
        .firstOrNull;
    final type = EventType(
      id: preset?.id ?? _ids.newId(),
      name: preset?.name ?? trimmed,
      sortOrder: types.length,
    );
    return switch (await _repository.saveTypes([...types, type])) {
      Ok() => Ok(type),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<void>> rename(
    String id,
    String name, {
    required List<String> shownNames,
  }) async {
    final Ledger ledger;
    switch (await _find(id)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        ledger = value;
    }
    if (BuiltinEventTypes.contains(id)) {
      return const Err(
        Failure.validation(failureCode: FailureCode.recordTypeBuiltin),
      );
    }
    final others = [
      for (final t in ledger.types)
        if (t.id != id) t,
    ];
    if (validateTypeName(name, _taken(others, shownNames))
        case final failure?) {
      return Err(failure);
    }
    return _repository.saveTypes([
      for (final t in ledger.types)
        t.id == id ? t.copyWith(name: name.trim()) : t,
    ]);
  }

  /// 행사가 있는 유형과 마지막 하나는 지울 수 없다.
  Future<Result<void>> delete(String id) async {
    final Ledger ledger;
    switch (await _find(id)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        ledger = value;
    }
    if (ledger.events.any((e) => e.typeId == id)) {
      return const Err(
        Failure.validation(failureCode: FailureCode.recordTypeInUse),
      );
    }
    if (ledger.types.length == 1) {
      return const Err(
        Failure.validation(failureCode: FailureCode.recordTypeLast),
      );
    }
    return _repository.saveTypes([
      for (final t in ledger.types)
        if (t.id != id) t,
    ]);
  }

  /// [id] 유형이 있는 장부. 없으면 `targetNotFound`.
  Future<Result<Ledger>> _find(String id) async =>
      switch (await _repository.get()) {
        Ok(:final value) when !value.types.any((t) => t.id == id) => const Err(
          Failure.notFound(failureCode: FailureCode.targetNotFound),
        ),
        final result => result,
      };

  /// 저장된 이름과, 지금 있는 기본 유형의 화면 이름.
  static List<String> _taken(List<EventType> types, List<String> shownNames) {
    final missing = {
      for (final p in _missingPresets(types, shownNames)) ...p.names,
    };
    return [
      for (final t in types) t.name,
      for (final name in shownNames)
        if (!missing.contains(name.toLowerCase())) name,
    ];
  }

  /// 지운 기본 유형과 그 유형으로 볼 이름들(한국어 · 지금 언어, 소문자).
  static Iterable<({String id, String name, Set<String> names})>
  _missingPresets(List<EventType> types, List<String> shownNames) sync* {
    for (final (index, seed) in BuiltinEventTypes.seeds.indexed) {
      if (types.any((t) => t.id == seed.id)) continue;
      yield (
        id: seed.id,
        name: seed.name,
        names: {
          seed.name.toLowerCase(),
          ?shownNames.elementAtOrNull(index)?.toLowerCase(),
        },
      );
    }
  }
}
