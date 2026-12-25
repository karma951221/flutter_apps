import 'package:core/core.dart';

import '../../common/text.dart';
import '../entity/person_draft.dart';
import 'phone_number.dart';

abstract final class PersonLimits {
  static const name = 30;
  static const memo = 500;
}

/// 저장할 수 없으면 까닭을, 괜찮으면 null.
Failure? validatePerson(PersonDraft draft) {
  final length = textLength(draft.name.trim());
  if (length < 1 || length > PersonLimits.name) {
    return const Failure.validation(failureCode: FailureCode.personNameLength);
  }
  if (draft.phone.trim().isNotEmpty && normalizePhone(draft.phone) == null) {
    return const Failure.validation(
      failureCode: FailureCode.personPhoneInvalid,
    );
  }
  return null;
}
