import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/presentation/theme/schedule_colors.dart';
import 'package:walk/presentation/theme/walk_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// CIE Lab 거리(ΔE76) — 눈에 보이는 색 차이.
double _distance(Color a, Color b) {
  List<double> lab(Color c) {
    double lin(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    final r = lin(c.r);
    final g = lin(c.g);
    final bl = lin(c.b);
    double f(double t) =>
        t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
    final x = f((0.4124 * r + 0.3576 * g + 0.1805 * bl) / 0.95047);
    final y = f(0.2126 * r + 0.7152 * g + 0.0722 * bl);
    final z = f((0.0193 * r + 0.1192 * g + 0.9505 * bl) / 1.08883);
    return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
  }

  final p = lab(a);
  final q = lab(b);
  return math.sqrt(
    math.pow(p[0] - q[0], 2) +
        math.pow(p[1] - q[1], 2) +
        math.pow(p[2] - q[2], 2),
  );
}

void main() {
  for (final entry in {
    'light': WalkTheme.light(),
    'dark': WalkTheme.dark(),
  }.entries) {
    group(entry.key, () {
      final theme = entry.value;
      final colors = theme.extension<ScheduleColors>()!;
      final surface = theme.colorScheme.surface;

      test('8색 모두 바탕과 3:1 이상', () {
        for (var i = 0; i < ScheduleColors.count; i++) {
          expect(
            _contrast(colors.of(i), surface),
            greaterThanOrEqualTo(3.0),
            reason: '색 $i',
          );
        }
      });

      test('막대 글자색은 색과 4.5:1 이상', () {
        for (var i = 0; i < ScheduleColors.count; i++) {
          expect(
            _contrast(colors.onColor(i), colors.of(i)),
            greaterThanOrEqualTo(4.5),
            reason: '색 $i',
          );
        }
      });

      test('8색은 서로 구별된다', () {
        for (var i = 0; i < ScheduleColors.count; i++) {
          for (var j = i + 1; j < ScheduleColors.count; j++) {
            expect(
              _distance(colors.of(i), colors.of(j)),
              greaterThan(24),
              reason: '$i · $j',
            );
          }
        }
      });

      test('범위 밖 index 도 던지지 않는다', () {
        expect(colors.of(-1), colors.of(0));
        expect(colors.of(8), colors.of(0));
        expect(colors.of(999), colors.of(0));
        expect(colors.onColor(-3), colors.onColor(0));
        expect(colors.onColor(8), colors.onColor(0));
      });
    });
  }

  test('기존 상태 색 확장도 그대로 남는다', () {
    expect(WalkTheme.light().extension<ScheduleColors>(), isNotNull);
    // 공유 테마의 상태 색 + 일정 색 + 벤더 색(비용 그래프) + 앱 색.
    expect(WalkTheme.light().extension<AppStatusColors>(), isNotNull);
    expect(WalkTheme.light().extensions.length, 4);
  });

  test('lerp · copyWith', () {
    final a = WalkTheme.light().extension<ScheduleColors>()!;
    final b = WalkTheme.dark().extension<ScheduleColors>()!;
    expect(a.lerp(b, 0).of(2), a.of(2));
    expect(a.lerp(b, 1).of(2), b.of(2));
    expect(a.lerp(null, 0.5), a);
    expect(a.copyWith(), a);
  });
}
