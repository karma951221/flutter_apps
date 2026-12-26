import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_contact.freezed.dart';

/// 연락처의 번호 하나. [raw] 는 적힌 그대로다.
typedef ContactPhone = ({String raw, bool isMobileLabel});

/// 전화번호부의 한 사람. 고른 것만 앱에 복사한다.
@freezed
class DeviceContact with _$DeviceContact {
  @override
  final String id;
  @override
  final String name;
  @override
  final List<ContactPhone> phones;

  const DeviceContact({
    required this.id,
    required this.name,
    this.phones = const [],
  });
}
