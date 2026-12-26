import 'package:freezed_annotation/freezed_annotation.dart';

import '../../person/entity/person.dart';

part 'person_ref.freezed.dart';

/// 화면에서 고른 사람. 새 사람은 기록과 함께 저장한다 — 닫으면 아무것도 남지 않는다.
@freezed
sealed class PersonRef with _$PersonRef {
  const factory PersonRef.existing(Person person) = ExistingPerson;

  /// 전화번호부에서 고른 사람. [fillPersonId] 가 있으면 새로 만들지 않고 그 사람에게 번호를 채운다.
  const factory PersonRef.contact({
    required String name,
    String? phone,
    String? fillPersonId,
  }) = ContactPerson;

  const factory PersonRef.named(String name) = NamedPerson;
}
