import 'package:bloc_test/bloc_test.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/location/entity/record_interval.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';
import 'package:walk/presentation/map/cubit/map_record_cubit.dart';
import 'package:walk/presentation/map/cubit/map_record_state.dart';
import 'package:walk/presentation/map/widget/record_interval_sheet.dart';

class _MockRecord extends MockCubit<MapRecordState> implements MapRecordCubit {}

MapRecordState _state(RecordMode mode, int sec) => MapRecordState(
  status: RecorderStatus.running(
    mode,
    stillDetection: mode == RecordMode.normal,
    intervalSec: sec,
  ),
  busy: false,
  hasPoints: true,
  loaded: true,
);

void main() {
  setUpAll(() => registerFallbackValue(const RecordInterval.normal()));

  group('recordIntervalLabel', () {
    late AppLocalizations ko;
    setUpAll(() async {
      ko = await AppLocalizations.delegate.load(const Locale('ko'));
    });

    test('아무 초나 읽기 좋게', () {
      String label(int s) => recordIntervalLabel(ko, RecordInterval.fixed(s));
      expect(recordIntervalLabel(ko, const RecordInterval.normal()), '평소');
      expect(label(5), '5초마다');
      expect(label(45), '45초마다');
      expect(label(60), '1분마다');
      expect(label(120), '2분마다');
      expect(label(150), '2분 30초마다');
      expect(label(600), '10분마다');
    });
  });

  late _MockRecord record;

  setUp(() {
    record = _MockRecord();
    when(() => record.setInterval(any())).thenAnswer((_) async {});
  });

  Future<void> open(WidgetTester tester, MapRecordState state) async {
    whenListen(
      record,
      const Stream<MapRecordState>.empty(),
      initialState: state,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<MapRecordCubit>.value(
          value: record,
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showRecordIntervalSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder tile(String key) => find.byKey(Key('record-interval-$key'));

  bool checked(String key) => find
      .descendant(of: tile(key), matching: find.byIcon(Icons.check))
      .evaluate()
      .isNotEmpty;

  testWidgets('프리셋에 없는 주기는 따로 고른 행으로 보인다', (tester) async {
    await open(tester, _state(RecordMode.dense, 150));

    expect(tile('150'), findsOneWidget);
    expect(find.text('2분 30초마다'), findsOneWidget);
    expect(checked('150'), isTrue);
    for (final key in ['normal', '5', '10', '30', '60']) {
      expect(checked(key), isFalse, reason: key);
    }
    expect(tile('custom'), findsOneWidget);
  });

  testWidgets('프리셋 주기면 따로 행을 더하지 않는다', (tester) async {
    await open(tester, _state(RecordMode.dense, 30));

    expect(checked('30'), isTrue);
    expect(find.byType(AppSelectTile), findsNWidgets(5)); // 평소 + 4
  });

  testWidgets('직접 정하기 — 범위 밖은 바로 아래 오류, 저장 못 함', (tester) async {
    await open(tester, _state(RecordMode.normal, 5));

    await tester.ensureVisible(tile('custom'));
    await tester.tap(tile('custom'));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('record-interval-custom-field'));
    expect(field, findsOneWidget);

    await tester.enterText(field, '4');
    await tester.pump();
    expect(find.text('5초에서 600초 사이로 적어 주세요'), findsOneWidget);
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    verifyNever(() => record.setInterval(any()));
    expect(field, findsOneWidget);

    await tester.enterText(field, '601');
    await tester.pump();
    expect(find.text('5초에서 600초 사이로 적어 주세요'), findsOneWidget);

    await tester.enterText(field, '150');
    await tester.pumpAndSettle(); // 오류 → 도움말 전환이 끝나도록
    expect(find.text('5초에서 600초 사이로 적어 주세요'), findsNothing);
    // 읽기 좋게 미리 보인다.
    expect(find.text('2분 30초마다'), findsOneWidget);
  });

  testWidgets('직접 정하기 — 저장하면 그 주기로 바꾸고 시트까지 닫는다', (tester) async {
    await open(tester, _state(RecordMode.normal, 5));

    await tester.ensureVisible(tile('custom'));
    await tester.tap(tile('custom'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('record-interval-custom-field')),
      '45',
    );
    await tester.pump();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    verify(() => record.setInterval(const RecordInterval.fixed(45))).called(1);
    expect(find.text('기록 주기'), findsNothing);
  });

  testWidgets('직접 정하기 — 숫자만 받고, 지금 고정 주기를 채워 둔다', (tester) async {
    await open(tester, _state(RecordMode.dense, 150));

    await tester.ensureVisible(tile('custom'));
    await tester.tap(tile('custom'));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('record-interval-custom-field'));
    expect(tester.widget<TextField>(field).controller!.text, '150');

    await tester.enterText(field, '4a5');
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, '45');
  });

  testWidgets('직접 정하기 — 취소하면 시트에 남고 아무것도 보내지 않는다', (tester) async {
    await open(tester, _state(RecordMode.normal, 5));

    await tester.ensureVisible(tile('custom'));
    await tester.tap(tile('custom'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    verifyNever(() => record.setInterval(any()));
    expect(find.text('기록 주기'), findsOneWidget);
  });

  testWidgets('직접 정하기 — 지금과 같은 주기면 보내지 않고 닫는다', (tester) async {
    await open(tester, _state(RecordMode.dense, 150));

    await tester.ensureVisible(tile('custom'));
    await tester.tap(tile('custom'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    verifyNever(() => record.setInterval(any()));
    expect(find.text('기록 주기'), findsNothing);
  });

  group('기록 끄기', () {
    Finder off() => find.byKey(const Key('record-interval-off'));

    testWidgets('기록 중이면 맨 아래 끄기 행 — 누르면 시트를 닫고 끈다', (tester) async {
      when(() => record.disable()).thenAnswer((_) async {});
      await open(tester, _state(RecordMode.normal, 5));

      await tester.ensureVisible(off());
      expect(find.text('기록 끄기'), findsOneWidget);
      await tester.tap(off());
      await tester.pumpAndSettle();

      verify(() => record.disable()).called(1);
      verifyNever(() => record.setInterval(any()));
      expect(find.text('기록 주기'), findsNothing);
      expect(find.text('위치 기록을 끄지 못했어요. 잠시 뒤 다시 시도해 주세요'), findsNothing);
    });

    testWidgets('꺼져 있으면 끄기 행이 없다', (tester) async {
      await open(
        tester,
        const MapRecordState(
          status: RecorderStatus.off(),
          busy: false,
          hasPoints: true,
          loaded: true,
        ),
      );

      expect(find.text('기록 주기'), findsOneWidget);
      expect(off(), findsNothing);
    });

    testWidgets('끄기에 실패하면 오류 스낵바', (tester) async {
      when(() => record.disable()).thenThrow(Exception('boom'));
      await open(tester, _state(RecordMode.dense, 30));

      await tester.ensureVisible(off());
      await tester.tap(off());
      await tester.pumpAndSettle();

      verify(() => record.disable()).called(1);
      expect(find.text('기록 주기'), findsNothing);
      expect(find.text('위치 기록을 끄지 못했어요. 잠시 뒤 다시 시도해 주세요'), findsOneWidget);
    });
  });
}
