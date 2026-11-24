import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/presentation/shell/widget/top_tab_label.dart';

void main() {
  Future<double> drawnWidth(WidgetTester tester, double width) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(width: width, child: const TopTabLabel('길찾기')),
        ),
      ),
    );
    return tester.getRect(find.text('길찾기')).width;
  }

  testWidgets('자리가 넉넉하면 그대로, 좁으면 자리에 맞게 줄인다', (tester) async {
    final natural = await drawnWidth(tester, 400);
    expect(natural, lessThan(400));
    expect(await drawnWidth(tester, 20), lessThanOrEqualTo(20.5));
  });
}
