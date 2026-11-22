import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../../theme/modak_colors.dart';

/// 스플래시 장면의 시간표 — 0~1 진행값 하나로 사람 · 불빛 원 · 글자를 정한다.
///
/// 첫 실행(2.5초) 기준: 사람은 0.3초부터 0.27초 간격으로 앞 둘 → 뒤 둘, 한 사람에 0.45초씩
/// 튀어 오르듯 앉는다. 불빛 원은 앉은 사람 수만큼 퍼지고, 1.7초부터 글자가 떠오른다.
/// 두 번째 실행부터는 같은 시간표를 1초로 눌러 쓴다.
abstract final class CampfireTimeline {
  static const fullDuration = Duration(milliseconds: 2500);
  static const shortDuration = Duration(milliseconds: 1000);

  static const _total = 2.5;
  static const _firstPersonAt = 0.3;
  static const _personGap = 0.27;
  static const _personPop = 0.45;
  static const _textFrom = 1.7;
  static const _textTo = 2.2;

  /// 앉는 순서 — 앞 왼쪽 · 앞 오른쪽 · 뒤 왼쪽 · 뒤 오른쪽.
  static const personCount = 4;

  /// [index] 번째 사람이 앉은 정도(0~1, 튀어 오르는 곡선을 지나 1 이 된다).
  static double person(double t, int index) {
    final start = (_firstPersonAt + _personGap * index) / _total;
    final end = start + _personPop / _total;
    return _phase(t, start, end, AppCurves.pop);
  }

  /// 불빛 원의 크기 비율 — 사람 없으면 0.55, 넷이 다 앉으면 1.
  static double glow(double t) {
    var seated = 0.0;
    for (var i = 0; i < personCount; i++) {
      seated += person(t, i).clamp(0.0, 1.0);
    }
    return 0.55 + 0.45 * seated / personCount;
  }

  /// 글자가 떠오른 정도(0~1).
  static double text(double t) =>
      _phase(t, _textFrom / _total, _textTo / _total, Curves.easeOut);

  static double _phase(double t, double start, double end, Curve curve) {
    if (t <= start) return 0;
    if (t >= end) return 1;
    return curve.transform((t - start) / (end - start));
  }
}

/// 장면 곡선 — 사람은 살짝 넘쳤다 돌아오며 앉는다.
abstract final class AppCurves {
  static const pop = Curves.easeOutBack;
}

/// 모닥불 둘레 장면. 좌표는 [아이콘](../../../../docs/brand/icon.svg)의 viewBox(160)를
/// 그대로 쓰고 크기에 맞춰 늘린다. 바탕(밤)은 화면이 칠한다.
class CampfirePainter extends CustomPainter {
  CampfirePainter({required this.progress, required this.flicker});

  /// 시간표 진행값(0~1).
  final double progress;

  /// 불꽃 일렁임(0~1, 오갔다 돌아온다). 애니메이션 줄이기면 0.
  final double flicker;

  static const _viewBox = 160.0;

  /// 사람 자리 — (x, 바닥 y, 크기, 색). 앞 둘이 크고 밝다(원근).
  static const _seats = [
    (24.0, 142.0, 1.15, ModakColors.person),
    (136.0, 142.0, 1.15, ModakColors.person),
    (40.0, 104.0, 0.8, ModakColors.personBack),
    (120.0, 104.0, 0.8, ModakColors.personBack),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / _viewBox;
    canvas
      ..save()
      ..scale(scale);

    // 불빛 원.
    canvas.drawCircle(
      const Offset(80, 96),
      52 * CampfireTimeline.glow(progress),
      Paint()..color = ModakColors.flame.withValues(alpha: 0.14),
    );

    // 뒤 사람이 불꽃 뒤에 앉는다 — 뒤 둘 → 불꽃 → 앞 둘 순으로 그린다.
    for (final i in [2, 3]) {
      _person(canvas, i);
    }
    _flame(canvas);
    for (final i in [0, 1]) {
      _person(canvas, i);
    }
    canvas.restore();
  }

  void _flame(Canvas canvas) {
    // 바닥(80, 113)을 축으로 위아래로 일렁인다.
    final stretch = 1 + 0.06 * (flicker - 0.5);
    final sway = 1.5 * (flicker - 0.5);
    canvas
      ..save()
      ..translate(80, 113)
      ..scale(1 / stretch, stretch)
      ..translate(-80 + sway, -113);
    final outer = Path()
      ..moveTo(80, 38)
      ..cubicTo(108, 72, 106, 110, 80, 113)
      ..cubicTo(54, 110, 52, 72, 80, 38)
      ..close();
    final inner = Path()
      ..moveTo(80, 76)
      ..cubicTo(93, 92, 92, 110, 80, 111)
      ..cubicTo(68, 110, 67, 92, 80, 76)
      ..close();
    canvas
      ..drawPath(outer, Paint()..color = ModakColors.flame)
      ..drawPath(inner, Paint()..color = ModakColors.ember)
      ..restore();
  }

  void _person(Canvas canvas, int index) {
    final pop = CampfireTimeline.person(progress, index);
    if (pop <= 0) return;
    final (x, y, size, color) = _seats[index];
    final paint = Paint()..color = color;
    canvas
      ..save()
      ..translate(x, y)
      // 바닥을 축으로 튀어 오른다(easeOutBack 이 1 을 살짝 넘긴다).
      ..scale(size * pop)
      ..drawCircle(const Offset(0, -22), 8, paint)
      ..drawPath(
        Path()
          ..moveTo(-14, 0)
          ..quadraticBezierTo(-14, -14, 0, -14)
          ..quadraticBezierTo(14, -14, 14, 0)
          ..close(),
        paint,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(CampfirePainter old) =>
      old.progress != progress || old.flicker != flicker;
}
