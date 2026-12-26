import 'package:core/core.dart';

import '../../common/text.dart';
import '../entity/entry_draft.dart';
import '../entity/event_choice.dart';

/// 물건 · 메모 · 금액 자릿수는 입력 칸이 막는다.
abstract final class EntryLimits {
  static const item = 200;
  static const memo = 500;
  static const typeName = 12;
  static const eventTitle = 50;

  /// 9,999억. 금액 칸의 자릿수와 같다.
  static const amountDigits = 12;
}

/// 저장할 수 없으면 까닭을, 괜찮으면 null.
Failure? validateEntry(EntryDraft draft) {
  if (draft.person == null) return _invalid(FailureCode.recordPersonRequired);
  if (writtenAmount(draft.amount) == null && blankToNull(draft.item) == null) {
    return _invalid(FailureCode.giveEntryEmpty);
  }
  return switch (draft.event) {
    NewEvent(:final title) => validateEventTitle(title),
    AutoEvent() || ExistingEvent() => null,
  };
}

/// 0원은 적지 않은 것과 같다.
int? writtenAmount(int? amount) => amount == null || amount < 1 ? null : amount;

/// [canBeBlank] 는 비우면 자동 이름이 되는 행사일 때만 참이다.
Failure? validateEventTitle(String raw, {bool canBeBlank = false}) {
  final length = textLength(raw.trim());
  final tooShort = length == 0 && !canBeBlank;
  return tooShort || length > EntryLimits.eventTitle
      ? _invalid(FailureCode.giveEventTitleLength)
      : null;
}

/// [takenNames] 는 저장된 이름과 화면에 보이는 이름. 대소문자만 다른 것도 겹친 것이다.
Failure? validateTypeName(String raw, Iterable<String> takenNames) {
  final name = raw.trim();
  final length = textLength(name);
  if (length < 1 || length > EntryLimits.typeName) {
    return _invalid(FailureCode.recordTypeNameLength);
  }
  return takenNames.any((t) => t.toLowerCase() == name.toLowerCase())
      ? _invalid(FailureCode.recordTypeNameTaken)
      : null;
}

Failure _invalid(FailureCode code) => Failure.validation(failureCode: code);
