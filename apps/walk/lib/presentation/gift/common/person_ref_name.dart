import '../../../domain/gift/ledger/entity/ledger.dart';
import '../../../domain/gift/ledger/entity/person_ref.dart';

extension PersonRefName on PersonRef {
  /// 고른 뒤에 이름을 고쳤을 수 있어, 저장된 사람은 [ledger] 의 지금 이름을 쓴다.
  String nameIn(Ledger? ledger) => switch (this) {
    ExistingPerson(:final person) =>
      ledger?.people.where((p) => p.id == person.id).firstOrNull?.name ??
          person.name,
    ContactPerson(:final name) || NamedPerson(:final name) => name,
  };
}
