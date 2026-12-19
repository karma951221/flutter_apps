import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/presentation/walk/widget/today_header.dart';

void main() {
  const range = AppSpacing.xl * 8;
  final fade = TodayHeaderDelegate.fadeExtent(range);

  test('교차 구간은 접히기 직전 xl × 2, 접을 거리가 짧으면 그만큼', () {
    expect(fade, AppSpacing.xl * 2);
    expect(TodayHeaderDelegate.fadeExtent(AppSpacing.md), AppSpacing.md);
  });

  test('애니메이션이면 교차 구간에서 0 → 1 로 이어진다', () {
    double at(double shrink) => TodayHeaderDelegate.compactness(
      shrinkOffset: shrink,
      range: range,
      animate: true,
    );
    expect(at(0), 0);
    expect(at(range - fade), 0);
    expect(at(range - fade / 2), closeTo(0.5, 1e-9));
    expect(at(range), 1);
    expect(at(range * 2), 1);
  });

  test('애니메이션 줄이기면 교차 구간 가운데에서 한 번에 바뀐다', () {
    double at(double shrink) => TodayHeaderDelegate.compactness(
      shrinkOffset: shrink,
      range: range,
      animate: false,
    );
    expect(at(range - fade / 2 - 1), 0);
    expect(at(range - fade / 2), 1);
  });

  test('접을 거리가 없으면 늘 펼침', () {
    expect(
      TodayHeaderDelegate.compactness(
        shrinkOffset: AppSpacing.xl,
        range: 0,
        animate: true,
      ),
      0,
    );
    expect(TodayHeaderDelegate.snapTarget(AppSpacing.xl, 0), isNull);
  });

  test('교차 구간 가운데서 멈추면 가까운 끝으로, 밖이면 그대로', () {
    final start = range - fade;
    expect(TodayHeaderDelegate.snapTarget(start / 2, range), isNull);
    expect(TodayHeaderDelegate.snapTarget(start, range), isNull);
    expect(TodayHeaderDelegate.snapTarget(start + 1, range), start);
    expect(TodayHeaderDelegate.snapTarget(range - 1, range), range);
    expect(TodayHeaderDelegate.snapTarget(range, range), isNull);
  });
}
