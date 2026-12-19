import 'package:intl/intl.dart';

/// 추정 비용 글. 1달러 이상은 소수 둘째 자리, 그 아래는 넷째 자리까지(끝 0 은 둘째 자리까지 남김) —
/// 한 번에 몇 센트도 안 나오는 사용량이 "$0.00" 으로 뭉개지지 않게. 0.0001 미만은 "<$0.0001".
abstract final class UsageCostFormat {
  static const _smallest = 0.0001;

  /// 단가를 모를 때.
  static const unknown = '—';

  static String usd(double value, String locale) {
    if (value > 0 && value < _smallest) {
      return '<${_format(_smallest, locale, 4)}';
    }
    return _format(value, locale, value >= 1 ? 2 : 4);
  }

  /// 앞에 +/− 를 붙인 차이. 0 이면 부호 없이.
  static String signedUsd(double value, String locale) {
    if (value == 0) return usd(0, locale);
    final sign = value > 0 ? '+' : '−';
    return '$sign${usd(value.abs(), locale)}';
  }

  static String _format(double value, String locale, int maxDigits) {
    final f = NumberFormat.currency(locale: locale, symbol: r'$')
      ..minimumFractionDigits = 2
      ..maximumFractionDigits = maxDigits;
    return f.format(value);
  }
}
