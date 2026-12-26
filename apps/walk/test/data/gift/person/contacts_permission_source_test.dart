import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/gift/person/contacts_permission_source.dart';
import 'package:permission/permission.dart';

void main() {
  test('아직 묻지 않은 것은 거부로 본다', () {
    const expected = {
      fc.PermissionStatus.granted: PermissionStatus.granted,
      fc.PermissionStatus.limited: PermissionStatus.granted,
      fc.PermissionStatus.denied: PermissionStatus.denied,
      fc.PermissionStatus.notDetermined: PermissionStatus.denied,
      fc.PermissionStatus.permanentlyDenied: PermissionStatus.permanentlyDenied,
      fc.PermissionStatus.restricted: PermissionStatus.permanentlyDenied,
    };
    for (final status in fc.PermissionStatus.values) {
      expect(ContactsPermissionSource.statusOf(status), expected[status]);
    }
  });
}
