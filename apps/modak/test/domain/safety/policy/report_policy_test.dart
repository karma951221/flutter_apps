import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/domain/safety/entity/report_reason.dart';
import 'package:modak/domain/safety/policy/report_policy.dart';

import '../../../support/fakes.dart';

void main() {
  test('빈 상세는 null, 앞뒤 공백은 지운다', () {
    expect(
      valueOf(ReportPolicy.normalizeDetail(ReportReason.spam, '  ')),
      null,
    );
    expect(
      valueOf(ReportPolicy.normalizeDetail(ReportReason.spam, ' 광고 ')),
      '광고',
    );
  });

  test('기타는 상세가 있어야 한다', () {
    expect(
      codeOf(ReportPolicy.normalizeDetail(ReportReason.other, null)),
      FailureCode.reportDetailRequired,
    );
    expect(
      codeOf(ReportPolicy.normalizeDetail(ReportReason.other, '이유')),
      isNull,
    );
  });

  test('501자는 reportDetailTooLong', () {
    expect(
      codeOf(ReportPolicy.normalizeDetail(ReportReason.scam, 'a' * 501)),
      FailureCode.reportDetailTooLong,
    );
  });
}
