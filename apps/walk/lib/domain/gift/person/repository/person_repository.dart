import 'package:core/core.dart';

import '../entity/person.dart';

/// 지우기는 기록 · 행사와 함께라 `LedgerUseCase.deletePerson` 이 맡는다.
/// 번호가 겹치면 `FailureCode.personPhoneTaken`.
abstract interface class PersonRepository {
  /// 이름순.
  Stream<Result<List<Person>>> watchAll();
  Future<Result<List<Person>>> getAll();
  Future<Result<Person?>> findById(String id);
  Future<Result<Person?>> findByPhone(String phone);

  Future<Result<void>> insert(Person person);
  Future<Result<void>> update(Person person);
}
