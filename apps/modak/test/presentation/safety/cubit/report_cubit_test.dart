import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/safety/entity/report_reason.dart';
import 'package:modak/domain/safety/entity/report_target.dart';
import 'package:modak/presentation/safety/cubit/report_cubit.dart';
import 'package:modak/presentation/safety/cubit/report_state.dart';

import '../../../support/mocks.dart';

void main() {
  late MockSafetyUseCase safety;
  const target = ReportTarget.message('m1');
  const already = Failure.validation(
    failureCode: FailureCode.reportAlreadySubmitted,
  );

  setUpAll(() {
    registerFallbackValue(target);
    registerFallbackValue(ReportReason.spam);
  });
  setUp(() => safety = MockSafetyUseCase());

  void stubReport(Result<void> result) => when(
    () => safety.report(any(), any(), detail: any(named: 'detail')),
  ).thenAnswer((_) async => result);

  blocTest<ReportCubit, ReportState>(
    '사유를 고르기 전에는 보내지 않는다',
    build: () => ReportCubit(safety, target),
    act: (cubit) => cubit.submit('내용'),
    expect: () => const <ReportState>[],
    verify: (_) => verifyNever(
      () => safety.report(any(), any(), detail: any(named: 'detail')),
    ),
  );

  blocTest<ReportCubit, ReportState>(
    '기타인데 상세가 비면 서버에 묻지 않고 detail 칸 실패',
    build: () => ReportCubit(safety, target),
    act: (cubit) => cubit
      ..selectReason(ReportReason.other)
      ..submit('  '),
    expect: () => [
      const ReportState(reason: ReportReason.other),
      isA<ReportState>().having(
        (s) => s.failure?.failureCode,
        'code',
        FailureCode.reportDetailRequired,
      ),
    ],
    verify: (_) => verifyNever(
      () => safety.report(any(), any(), detail: any(named: 'detail')),
    ),
  );

  blocTest<ReportCubit, ReportState>(
    '보내면 submitting 뒤 sent',
    setUp: () => stubReport(const Ok(null)),
    build: () => ReportCubit(safety, target),
    seed: () => const ReportState(reason: ReportReason.spam),
    act: (cubit) => cubit.submit(''),
    expect: () => const [
      ReportState(reason: ReportReason.spam, status: ReportStatus.submitting),
      ReportState(reason: ReportReason.spam, status: ReportStatus.sent),
    ],
    verify: (_) => verify(
      () => safety.report(target, ReportReason.spam, detail: ''),
    ).called(1),
  );

  blocTest<ReportCubit, ReportState>(
    '서버가 거절하면 editing 으로 돌아와 실패를 담는다',
    setUp: () => stubReport(const Err(already)),
    build: () => ReportCubit(safety, target),
    seed: () => const ReportState(reason: ReportReason.spam),
    act: (cubit) => cubit.submit(''),
    skip: 1,
    expect: () => const [
      ReportState(reason: ReportReason.spam, failure: already),
    ],
  );
}
