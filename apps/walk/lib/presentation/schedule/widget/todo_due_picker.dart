import 'package:flutter/material.dart';

/// 마감 날짜 고르기. 고르지 않으면 null.
Future<DateTime?> pickTodoDue(
  BuildContext context, {
  required DateTime? current,
  required DateTime today,
}) async {
  FocusScope.of(context).unfocus();
  final initial = current ?? today;
  final first = DateTime(today.year - 1);
  final last = DateTime(today.year + 5, 12, 31);
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: initial.isBefore(first) ? initial : first,
    lastDate: initial.isAfter(last) ? initial : last,
  );
  return picked == null
      ? null
      : DateTime(picked.year, picked.month, picked.day);
}
