import 'package:core/core.dart';

import '../../common/text.dart';
import '../entity/record_draft.dart';
import '../entity/record_type.dart';

abstract final class RecordLimits {
  static const title = 200;
  static const reason = 50;
  static const memo = 500;
  static const typeName = 12;

  /// 9,999억. 금액 칸의 자릿수와 같다.
  static const amountDigits = 12;
}

/// 저장할 수 없으면 까닭을, 괜찮으면 null. 물건은 이름, 돈은 금액이 필수다.
///
/// 숨긴 유형은 막지 않는다 — 옛 기록을 고치거나 아이디어를 선물로 바꿀 때 쓴다.
Failure? validateRecord(RecordDraft draft, RecordType type) {
  if (draft.personId == null) {
    return const Failure.validation(
      failureCode: FailureCode.recordPersonRequired,
    );
  }
  final title = textLength(draft.title.trim());
  if ((!type.isCash && title == 0) || title > RecordLimits.title) {
    return const Failure.validation(failureCode: FailureCode.recordTitleLength);
  }
  final amount = draft.amount ?? 0;
  if (amount < 0 || (type.isCash && amount == 0)) {
    return const Failure.validation(
      failureCode: FailureCode.recordAmountRequired,
    );
  }
  return null;
}
