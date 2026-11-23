import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/presentation/alarm/widget/reorder_motion.dart';

void main() {
  Future<void> pump(WidgetTester tester, List<int> order, {bool reduced = false}) =>
      tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Column(
              children: [
                for (final id in order)
                  ReorderMotion(
                    key: ValueKey(id),
                    child: SizedBox(height: 50, width: 100, child: Text('$id')),
                  ),
              ],
            ),
          ),
        ),
      );

  double painted(WidgetTester tester, int id) =>
      tester.renderObject<RenderReorderMotion>(find.byKey(ValueKey(id))).debugPaintedOffset.dy;

  testWidgets('자리가 바뀌면 옛 자리에서 시작해 새 자리로 움직인다', (tester) async {
    await pump(tester, [1, 2, 3]);
    expect(
      [
        for (final id in [1, 2, 3]) painted(tester, id),
      ],
      [0, 50, 100],
    );

    await pump(tester, [3, 1, 2]);
    // 새 순서의 첫 프레임은 아직 옛 자리 — 튀지 않는다.
    expect(
      [
        for (final id in [1, 2, 3]) painted(tester, id),
      ],
      [0, 50, 100],
    );

    await tester.pump();
    await tester.pump(AppMotion.medium ~/ 2);
    expect(painted(tester, 3), inExclusiveRange(0, 100));
    expect(painted(tester, 1), inExclusiveRange(0, 50));

    await tester.pumpAndSettle();
    expect(
      [
        for (final id in [1, 2, 3]) painted(tester, id),
      ],
      [50, 100, 0],
    );
  });

  testWidgets('움직이는 중에 또 바뀌면 보이던 자리에서 이어 움직인다', (tester) async {
    await pump(tester, [1, 2]);
    await pump(tester, [2, 1]);
    await tester.pump();
    await tester.pump(AppMotion.medium ~/ 2);
    final midway = painted(tester, 1);

    await pump(tester, [1, 2]);
    expect(painted(tester, 1), moreOrLessEquals(midway, epsilon: 0.1));
    await tester.pumpAndSettle();
    expect(painted(tester, 1), 0);
  });

  testWidgets('애니메이션 줄이기면 바로 새 자리', (tester) async {
    await pump(tester, [1, 2], reduced: true);
    await pump(tester, [2, 1], reduced: true);

    expect(painted(tester, 1), 50);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('새로 생긴 행은 움직이지 않는다', (tester) async {
    await pump(tester, [1]);
    await pump(tester, [1, 2]);

    expect(painted(tester, 2), 50);
  });

  testWidgets('움직이는 중에도 새 자리에서 눌린다', (tester) async {
    await pump(tester, [1, 2]);
    await pump(tester, [2, 1]);

    expect(tester.getTopLeft(find.byKey(const ValueKey(1))).dy, 50);
    await tester.pumpAndSettle();
  });
}
