import 'package:flutter/services.dart';

import '../../domain/common/calendar_date.dart';
import '../../domain/person/entity/relation.dart';
import '../../domain/record/entity/direction.dart';

String formatNumber(int value) =>
    value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

String formatWon(int amount) => '${formatNumber(amount)}원';

String formatDate(CalendarDate date) =>
    '${date.year}. ${date.month}. ${date.day}.';

String formatMonthDay(CalendarDate date) => '${date.month}월 ${date.day}일';

extension RelationLabel on Relation {
  String get label => switch (this) {
    Relation.family => '가족',
    Relation.partner => '연인',
    Relation.friend => '친구',
    Relation.work => '직장',
    Relation.other => '기타',
  };
}

extension DirectionLabel on Direction {
  String get label => switch (this) {
    Direction.given => '줬어요',
    Direction.received => '받았어요',
  };
}

/// 금액 칸. 숫자만 받고 세 자리마다 쉼표를 넣는다.
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter({required this.maxDigits});

  final int maxDigits;

  static int? parse(String text) =>
      int.tryParse(text.replaceAll(RegExp(r'\D'), ''));

  static String format(int? amount) =>
      amount == null ? '' : formatNumber(amount);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) return oldValue;
    final text = format(int.tryParse(digits));
    // 커서 뒤에 남은 숫자 수를 지켜 가운데를 고쳐도 커서가 튀지 않게 한다.
    final end = newValue.selection.end;
    final digitsAfter = end < 0
        ? 0
        : newValue.text.substring(end).replaceAll(RegExp(r'\D'), '').length;
    var offset = text.length;
    for (var left = digitsAfter; left > 0 && offset > 0; offset--) {
      if (text[offset - 1] != ',') left--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
