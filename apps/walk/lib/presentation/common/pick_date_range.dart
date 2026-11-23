import 'package:flutter/material.dart';

/// 달력에서 기간을 고른다. 하루만 고르려면 같은 날을 두 번 누른다.
///
/// 앱 테마의 TextButton 은 폭을 가득 채운다(`Size.fromHeight`). 달력 앱바의 [저장] 은
/// 폭이 정해지지 않은 자리라 그대로 두면 레이아웃이 깨진다 — 최소 크기만 푼다.
Future<DateTimeRange?> pickDateRange(
  BuildContext context, {
  required DateTime firstDate,
  required DateTime lastDate,
  required DateTime currentDate,
}) => showDateRangePicker(
  context: context,
  firstDate: firstDate,
  lastDate: lastDate,
  currentDate: currentDate,
  builder: (context, child) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textButtonTheme: TextButtonThemeData(
          style: (theme.textButtonTheme.style ?? const ButtonStyle()).copyWith(
            minimumSize: const WidgetStatePropertyAll(Size.zero),
          ),
        ),
      ),
      child: child!,
    );
  },
);
