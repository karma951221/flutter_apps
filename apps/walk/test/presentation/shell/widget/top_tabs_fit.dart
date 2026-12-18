import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/presentation/shell/widget/top_tabs.dart';

/// 앱바의 [TopTabs] 라벨들을 왼쪽부터 읽는다.
List<String?> topTabLabels(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(of: find.byType(TopTabs), matching: find.byType(Text)),
    )
    .map((t) => t.data)
    .toList();

/// 앱바 한 줄의 [TopTabs] 가 잘리지 않고 들어가는지 — 도구 · 기록 탭이 함께 쓴다.
///
/// - 라벨마다 한 줄에 다 그려진다(말줄임 · 잘림 없음).
/// - 라벨끼리 겹치지 않고, 앱바 안 · 첫 동작 아이콘보다 왼쪽에 있다.
/// - 넘쳐서 줄였더라도 [minScale] 배 아래로는 줄지 않는다.
void expectTopTabsFit(WidgetTester tester, {double minScale = 0.8}) {
  final bar = tester.getRect(find.byType(AppBar));
  final texts = find.descendant(
    of: find.byType(TopTabs),
    matching: find.byType(Text),
  );
  final count = texts.evaluate().length;
  expect(count, greaterThanOrEqualTo(2));
  final actionLefts = [
    for (final e
        in find
            .descendant(
              of: find.byType(AppBar),
              matching: find.byType(IconButton),
            )
            .evaluate())
      tester.getRect(find.byWidget(e.widget)).left,
  ];
  final actionsLeft = actionLefts.isEmpty
      ? bar.right
      : actionLefts.reduce((a, b) => a < b ? a : b);

  double? previousRight;
  for (var i = 0; i < count; i++) {
    final label = texts.at(i);
    final rect = tester.getRect(label);
    final paragraph = tester.renderObject<RenderParagraph>(label);
    expect(paragraph.didExceedMaxLines, isFalse, reason: 'label ${i + 1}');
    final intrinsic = paragraph.getMaxIntrinsicWidth(double.infinity);
    expect(
      paragraph.size.width,
      greaterThanOrEqualTo(intrinsic - 0.5),
      reason: 'label ${i + 1} is clipped',
    );
    expect(
      rect.width / intrinsic,
      greaterThanOrEqualTo(minScale),
      reason: 'label ${i + 1} shrunk too much',
    );
    expect(rect.left, greaterThanOrEqualTo(bar.left));
    expect(rect.right, lessThanOrEqualTo(actionsLeft + 0.5));
    if (previousRight != null) {
      expect(rect.left, greaterThanOrEqualTo(previousRight - 0.5));
    }
    previousRight = rect.right;
  }
}

/// 테스트 기본 글꼴(Ahem)은 라틴 글자를 정사각형으로 그려 실제보다 훨씬 넓다. 폭 검사가 실기기와
/// 비슷하도록 Flutter SDK 에 든 Roboto(Medium — 라벨 굵기)를 'Roboto' 로 올린다. 한글 · 일본어는
/// 테스트에 글꼴이 없어 실제보다 좁게 그려진다 — ko · ja 폭은 에뮬레이터 스크린샷으로 확인했다
/// (apps/walk/docs/status.md).
Future<void> loadRobotoForTest() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final file = File(
    '$root/bin/cache/artifacts/material_fonts/Roboto-Medium.ttf',
  );
  if (!file.existsSync()) return;
  final bytes = file.readAsBytesSync();
  await (FontLoader(
    'Roboto',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}
