import 'dart:io';
import 'dart:ui' as ui;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/presentation/translate/page/translate_crop_page.dart';

/// 가로 [w] × 세로 [h] 단색 PNG 파일.
Future<File> _png(Directory dir, int w, int h) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF808080),
  );
  final image = await recorder.endRecording().toImage(w, h);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('${dir.path}/p.png');
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  return file;
}

void main() {
  testWidgets('모서리를 끌어 영역을 바꾸고 [번역]이 0~1 영역을 돌려준다', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final dir = await tester.runAsync(
      () => Directory.systemTemp.createTemp('crop'),
    );
    addTearDown(() => dir!.delete(recursive: true));
    final file = (await tester.runAsync(() => _png(dir!, 400, 400)))!;

    TranslateRect? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  result = await TranslateCropPage.open(context, file.path),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    // 사진 크기를 읽는 동안 로딩이 돌아 settle 하지 않는다 — 전환만 넘긴다.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // 이미지 크기를 읽을 때까지.
    for (
      var i = 0;
      i < 20 && find.byKey(const Key('translate-crop-area')).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    final area = tester.getRect(find.byKey(const Key('translate-crop-area')));
    // 정사각 사진이 폭에 맞춰 가운데. 왼위 모서리(5%)를 오른아래로 끈다.
    final side = area.width;
    final top = area.top + (area.height - side) / 2;
    final corner = Offset(area.left + side * 0.05, top + side * 0.05);
    final gesture = await tester.startGesture(corner);
    await gesture.moveBy(const Offset(20, 0));
    await gesture.moveBy(Offset(side * 0.25 - 20, side * 0.25));
    await gesture.up();
    await tester.pump();

    await tester.tap(find.byKey(const Key('translate-crop-go')));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.left, closeTo(0.30, 0.02));
    expect(result!.top, closeTo(0.30, 0.02));
    expect(result!.right, closeTo(0.95, 0.01));
    expect(result!.bottom, closeTo(0.95, 0.01));
  });
}
