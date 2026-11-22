import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/safety/entity/report_reason.dart';
import 'package:modak/domain/safety/entity/report_target.dart';
import 'package:modak/domain/safety/usecase/safety_use_case.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(const ReportTarget.user('x'));
    registerFallbackValue(ReportReason.spam);
  });

  test('report 는 상세를 다듬고, 기타에 상세가 없으면 서버에 묻지 않는다', () async {
    final safety = MockSafetyRepository();
    final useCase = DefaultSafetyUseCase(safety);
    when(
      () => safety.report(any(), any(), detail: any(named: 'detail')),
    ).thenAnswer((_) async => const Ok(null));

    expect(
      codeOf(
        await useCase.report(const ReportTarget.user('u1'), ReportReason.other),
      ),
      FailureCode.reportDetailRequired,
    );
    verifyNever(
      () => safety.report(any(), any(), detail: any(named: 'detail')),
    );

    await useCase.report(
      const ReportTarget.message('m1'),
      ReportReason.spam,
      detail: '  ',
    );
    verify(
      () => safety.report(
        const ReportTarget.message('m1'),
        ReportReason.spam,
        detail: null,
      ),
    ).called(1);
  });
}
