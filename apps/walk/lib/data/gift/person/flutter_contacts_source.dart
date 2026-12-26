import 'package:core/core.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:injectable/injectable.dart';

import '../../../domain/gift/person/entity/device_contact.dart';
import '../../../domain/gift/person/repository/contact_source.dart';

/// 이름과 번호만 읽는다.
@LazySingleton(as: ContactSource)
class FlutterContactsSource implements ContactSource {
  @override
  Future<Result<List<DeviceContact>>> load() async {
    try {
      final contacts = await fc.FlutterContacts.getAll(
        properties: {fc.ContactProperty.phone},
      );
      return Ok([
        for (final (index, contact) in contacts.indexed)
          DeviceContact(
            id: contact.id ?? 'contact-$index',
            name: contact.displayName ?? '',
            phones: [
              for (final phone in contact.phones)
                (
                  raw: phone.number,
                  isMobileLabel: phone.label.label == fc.PhoneLabel.mobile,
                ),
            ],
          ),
      ]);
    } catch (error) {
      return Err(
        Failure.unknown(
          message: error.toString(),
          failureCode: FailureCode.contactsLoadFailed,
        ),
      );
    }
  }
}
