import 'dart:math';

import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../format/schedule_format.dart';
import 'day_layout.dart';
import 'month_cell.dart';

/// 시간 눈금의 크기 · 글자. 글자 배율을 따라 커진다.
class TimeGridMetrics {
  factory TimeGridMetrics.of(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cell = MonthCellMetrics.of(context);
    final is24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final labels = [
      for (var h = 0; h < Duration.hoursPerDay; h++)
        ScheduleFormat.hourFor(l10n, h, is24Hour: is24Hour),
    ];
    final widest = labels
        .map(
          (label) => TextPainter.computeWidth(
            text: TextSpan(text: label, style: cell.smallStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          ),
        )
        .reduce(max);
    return TimeGridMetrics._(
      cell,
      labels,
      min(
        widest + AppSpacing.sm,
        MediaQuery.sizeOf(context).width * _maxGutterFraction,
      ),
    );
  }

  const TimeGridMetrics._(this.cell, this.hourLabels, this.gutterWidth);

  /// 시각 칸의 최대 폭(화면에 대한 비율) — 넘치면 글자를 줄인다.
  static const _maxGutterFraction = 0.2;

  /// 종일 칸에 한 번에 보이는 줄 수. 반 줄은 더 있다는 표시다.
  static const _maxBarRows = 3.5;

  final MonthCellMetrics cell;

  /// 0시부터의 시각 글.
  final List<String> hourLabels;

  /// 왼쪽 시각 칸의 폭.
  final double gutterWidth;

  /// 가장 짧은 일정에도 글 한 줄이 들어간다.
  double get hourHeight =>
      cell.lineHeight * Duration.minutesPerHour / kMinVisibleMinutes;

  double get dayHeight => hourHeight * Duration.hoursPerDay;

  double offsetOf(int minute) => hourHeight * minute / Duration.minutesPerHour;

  /// 눈금에서 [dy] 자리의 분. 줄에 꼭 맞은 자리가 소수 오차로 앞 분이 되지 않게 조금 더한다.
  int minuteAt(double dy) =>
      (dy / hourHeight * Duration.minutesPerHour + precisionErrorTolerance)
          .floor();

  /// 날짜 머리 — 요일 · 날짜, 공휴일 이름 줄([holiday]), 남은 할 일 수 줄([todos], 주 보기).
  double headerHeight({required bool holiday, bool todos = false}) =>
      cell.lineHeight * (1 + (holiday ? 1 : 0) + (todos ? 1 : 0)) +
      cell.dateHeight +
      AppSpacing.sm;

  /// 종일 막대 한 줄.
  double get barHeight => cell.lineHeight + AppSpacing.sm;

  /// 막대 [rows] 줄과, 빈 곳을 길게 누를 반 줄.
  double barsHeight(int rows) => barHeight * max(1, rows + 0.5);

  /// 종일 칸의 높이. 넘치는 줄은 스크롤.
  double stripHeight(int rows) =>
      min(barsHeight(rows), barHeight * _maxBarRows);
}
