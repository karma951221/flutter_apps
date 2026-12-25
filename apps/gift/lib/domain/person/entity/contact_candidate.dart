import 'package:freezed_annotation/freezed_annotation.dart';

part 'contact_candidate.freezed.dart';

/// 가져오기 목록의 한 줄.
@freezed
class ContactCandidate with _$ContactCandidate {
  @override
  final String contactId;
  @override
  final String name;

  /// 저장할 번호 하나. 쓸 만한 번호가 없으면 null.
  @override
  final String? phone;
  @override
  final bool isRegistered;

  const ContactCandidate({
    required this.contactId,
    required this.name,
    this.phone,
    this.isRegistered = false,
  });
}
