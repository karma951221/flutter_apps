import 'package:core/core.dart';

import '../entity/person.dart';

/// 번호가 겹치면 `FailureCode.personPhoneTaken`.
abstract interface class PersonRepository {
  /// 이름순.
  Stream<Result<List<Person>>> watchAll();
  Stream<Result<Person?>> watchById(String id);
  Future<Result<List<Person>>> getAll();
  Future<Result<Person?>> findById(String id);
  Future<Result<Person?>> findByPhone(String phone);

  /// 한 트랜잭션. 하나라도 실패하면 아무도 저장하지 않는다.
  Future<Result<void>> insertAll(List<Person> people);
  Future<Result<void>> update(Person person);

  /// 메모 · 기념일 · 기록도 함께 지워진다.
  Future<Result<void>> delete(String id);
  Future<Result<int>> recordCount(String id);
}
