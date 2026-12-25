import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:permission/permission.dart';

/// 연락처 읽기 권한. 영구 거부는 [request] 의 결과로만 알 수 있다 — Android 의 확인은
/// 아직 묻지 않은 것과 영구 거부를 구분하지 못한다.
class ContactsPermissionSource implements PermissionSource {
  const ContactsPermissionSource();

  @override
  Future<PermissionStatus> check() async => statusOf(
    await fc.FlutterContacts.permissions.check(fc.PermissionType.read),
  );

  @override
  Future<PermissionStatus> request() async => statusOf(
    await fc.FlutterContacts.permissions.request(fc.PermissionType.read),
  );

  @override
  Future<void> openSettings() => fc.FlutterContacts.permissions.openSettings();

  static PermissionStatus statusOf(fc.PermissionStatus status) =>
      switch (status) {
        fc.PermissionStatus.granted ||
        fc.PermissionStatus.limited => PermissionStatus.granted,
        fc.PermissionStatus.denied ||
        fc.PermissionStatus.notDetermined => PermissionStatus.denied,
        fc.PermissionStatus.permanentlyDenied ||
        fc.PermissionStatus.restricted => PermissionStatus.permanentlyDenied,
      };
}
