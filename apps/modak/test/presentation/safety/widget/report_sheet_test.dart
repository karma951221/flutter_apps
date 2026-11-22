import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/safety/entity/report_reason.dart';
import 'package:modak/domain/safety/entity/report_target.dart';
import 'package:modak/presentation/safety/cubit/report_cubit.dart';
import 'package:modak/presentation/safety/widget/report_sheet.dart';

import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

void main() {
  late MockSafetyUseCase safety;
  bool? result;

  setUpAll(() {
    registerFallbackValue(const ReportTarget.user('u'));
    registerFallbackValue(ReportReason.spam);
  });
  setUp(() {
    safety = MockSafetyUseCase();
    result = null;
    getIt.registerFactoryParam<ReportCubit, ReportTarget, dynamic>(
      (target, _) => ReportCubit(safety, target),
    );
  });
  tearDown(getIt.reset);

  Future<void> open(WidgetTester tester) async {
    await pumpApp(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: AppButton.primary(
            key: const Key('open'),
            label: '열기',
            onPressed: () async => result = await showReportSheet(
              context,
              const ReportTarget.user('u2'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
  }

  testWidgets('사유 6개가 있고, 고르기 전에는 보낼 수 없다', (tester) async {
    await open(tester);

    expect(find.byType(AppSelectTile), findsNWidgets(6));
    final button = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('report-submit')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('보내면 시트를 닫고 "신고를 받았어요" 를 띄운다', (tester) async {
    when(
      () => safety.report(any(), any(), detail: any(named: 'detail')),
    ).thenAnswer((_) async => const Ok(null));
    await open(tester);

    await tester.tap(find.byKey(const Key('report-reason-harassment')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('report-submit')));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(find.text('신고를 받았어요'), findsOneWidget);
    verify(
      () => safety.report(
        const ReportTarget.user('u2'),
        ReportReason.harassment,
        detail: '',
      ),
    ).called(1);
  });

  testWidgets('기타인데 상세가 없으면 상세 칸 아래에 알린다', (tester) async {
    await open(tester);

    await tester.ensureVisible(find.byKey(const Key('report-reason-other')));
    await tester.tap(find.byKey(const Key('report-reason-other')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('report-submit')));
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('report-detail')),
    );
    expect(field.decoration?.errorText, isNotNull);
    expect(result, isNull);
  });
}
