import 'package:flutter/material.dart';

import '../../../domain/gift/common/calendar_date.dart';

/// 날짜 창을 띄운다. 그냥 닫으면 null.
Future<CalendarDate?> pickCalendarDate(
  BuildContext context,
  CalendarDate current,
) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: current.toLocalDateTime(),
    firstDate: DateTime(1950),
    lastDate: DateTime(2100),
    // 테마의 TextButton 은 폭을 꽉 채워 취소 · 확인이 세로로 쌓인다.
    builder: (context, child) =>
        TextButtonTheme(data: const TextButtonThemeData(), child: child!),
  );
  return picked == null ? null : CalendarDate.fromDateTime(picked);
}
