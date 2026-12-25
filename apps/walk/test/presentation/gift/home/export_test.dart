import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/export/ledger_csv.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/ledger_seed.dart';
import '../../../support/pump_gift.dart';

class _FakeExporter implements LedgerExporter {
  final shared = <({String csv, String fileName})>[];
  Result<void> result = const Ok(null);

  @override
  Future<Result<void>> share(String csv, String fileName) async {
    shared.add((csv: csv, fileName: fileName));
    return result;
  }
}

void main() {
  Future<_FakeExporter> open(
    WidgetTester tester, {
    Locale locale = const Locale('ko'),
    Future<void> Function(TestApp app)? seed,
  }) async {
    await pumpGift(tester, locale: locale, seed: seed);
    final exporter = _FakeExporter();
    getIt.registerSingleton<LedgerExporter>(exporter);
    return exporter;
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
  }

  Future<void> seed(TestApp app) => app.addEntry('민수', amount: 100000);

  testWidgets('기록이 없으면 내보내기가 없다', (tester) async {
    await open(tester);
    await openMenu(tester);

    expect(find.text('행사 만들기'), findsOneWidget);
    expect(find.text('내보내기'), findsNothing);
  });

  testWidgets('담기는 것을 알린 뒤 오늘 날짜의 파일 이름으로 넘긴다', (tester) async {
    final exporter = await open(tester, seed: seed);
    await openMenu(tester);
    await tapText(tester, '내보내기');

    expect(find.textContaining('이름, 전화번호, 금액'), findsOneWidget);
    expect(exporter.shared, isEmpty);

    await tester.tap(find.widgetWithText(TextButton, '내보내기'));
    await tester.pumpAndSettle();

    final sent = exporter.shared.single;
    expect(sent.fileName, '주고받기_20261225.csv');
    expect(sent.csv, startsWith('\uFEFF날짜,행사,유형,사람,전화번호,방향,금액,물건,메모\r\n'));
    expect(sent.csv, contains('2026-12-25,민수 결혼,결혼,민수,,줬어요,100000,,\r\n'));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('취소하면 넘기지 않는다', (tester) async {
    final exporter = await open(tester, seed: seed);
    await openMenu(tester);
    await tapText(tester, '내보내기');
    await tapText(tester, '취소');

    expect(exporter.shared, isEmpty);
  });

  testWidgets('영어는 머리 · 방향 · 유형 · 행사 이름과 파일 이름이 영어다', (tester) async {
    final exporter = await open(tester, locale: const Locale('en'), seed: seed);
    await openMenu(tester);
    await tapText(tester, 'Export');
    await tester.tap(find.widgetWithText(TextButton, 'Export'));
    await tester.pumpAndSettle();

    final sent = exporter.shared.single;
    expect(sent.fileName, 'Give-and-Take_20261225.csv');
    expect(
      sent.csv,
      startsWith(
        '\uFEFFDate,Event,Type,Person,Phone,Direction,Amount,Item,Memo\r\n',
      ),
    );
    expect(sent.csv, contains('민수’s wedding,Wedding,민수,,Given,100000'));
  });

  testWidgets('장례의 행사 이름은 화면처럼 그 집의 것이다', (tester) async {
    final exporter = await open(
      tester,
      seed: (app) =>
          app.addEntry('민수', type: BuiltinEventTypes.funeral, amount: 50000),
    );
    await openMenu(tester);
    await tapText(tester, '내보내기');
    await tester.tap(find.widgetWithText(TextButton, '내보내기'));
    await tester.pumpAndSettle();

    expect(exporter.shared.single.csv, contains(',민수네 장례,장례,민수,'));
  });

  testWidgets('실패하면 오류 스낵바', (tester) async {
    final exporter = await open(tester, seed: seed);
    exporter.result = const Err(Failure.unknown());
    await openMenu(tester);
    await tapText(tester, '내보내기');
    await tester.tap(find.widgetWithText(TextButton, '내보내기'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
  });
}
