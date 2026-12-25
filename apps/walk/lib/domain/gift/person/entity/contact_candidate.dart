import 'package:freezed_annotation/freezed_annotation.dart';

part 'contact_candidate.freezed.dart';

/// 사람을 고를 때 보이는 연락처 한 줄.
@freezed
class ContactCandidate with _$ContactCandidate {
  @override
  final String contactId;
  @override
  final String name;

  /// 저장할 번호 하나. 쓸 만한 번호가 없으면 null.
  @override
  final String? phone;

  /// 이 연락처인 사람. 번호가 같거나, 번호 없는 연락처면 번호 없이 같은 이름이다.
  @override
  final String? registeredPersonId;

  /// 번호 없이 이름만 같은 사람이 하나뿐일 때의 그 사람. 같은 사람인지는 사용자가 안다.
  @override
  final String? sameNamePersonId;

  const ContactCandidate({
    required this.contactId,
    required this.name,
    this.phone,
    this.registeredPersonId,
    this.sameNamePersonId,
  });

  bool get isRegistered => registeredPersonId != null;
}
