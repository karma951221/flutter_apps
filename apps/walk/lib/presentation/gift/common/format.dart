import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/gift/common/calendar_date.dart';
import '../../../domain/gift/ledger/entity/direction.dart';

String formatNumber(int value) =>
    value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

String formatWon(AppLocalizations l10n, int amount) =>
    l10n.walkGiftWon(formatNumber(amount));

/// `2026. 5. 2.` — 언어마다의 짧은 날짜.
String formatDate(AppLocalizations l10n, CalendarDate date) =>
    DateFormat.yMd(l10n.localeName).format(date.toLocalDateTime());

/// `6월 13일` — 연도별 묶음 안에서는 연도를 다시 적지 않는다.
String formatMonthDay(AppLocalizations l10n, CalendarDate date) =>
    DateFormat.MMMd(l10n.localeName).format(date.toLocalDateTime());

extension DirectionLabel on Direction {
  String label(AppLocalizations l10n) => switch (this) {
    Direction.given => l10n.walkGiftGiven,
    Direction.received => l10n.walkGiftReceived,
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
