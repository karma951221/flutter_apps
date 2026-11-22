import 'package:core/core.dart';

import '../entity/report_reason.dart';

/// 신고 상세 규칙(safety 결정 2) — 앞뒤 공백을 지운 뒤 500자 이하, 기타(`other`)면 1자 이상.
/// 빈 상세는 null 로 보낸다.
abstract final class ReportPolicy {
  static const detailMax = 500;

  static Result<String?> normalizeDetail(ReportReason reason, String? detail) {
    final trimmed = detail?.trim();
    final value = trimmed == null || trimmed.isEmpty ? null : trimmed;
    if (value == null && reason == ReportReason.other) {
      return const Err(
        Failure.validation(
          message: '기타 사유는 내용을 적어 주세요',
          field: 'detail',
          failureCode: FailureCode.reportDetailRequired,
        ),
      );
    }
    if (value != null && value.runes.length > detailMax) {
      return const Err(
        Failure.validation(
          message: '상세 설명은 $detailMax자 이하여야 합니다',
          field: 'detail',
          failureCode: FailureCode.reportDetailTooLong,
        ),
      );
    }
    return Ok(value);
  }
}
