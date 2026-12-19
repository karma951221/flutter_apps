import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:walk/presentation/settings/format/usage_cost_format.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  test('1달러 이상은 소수 둘째 자리', () {
    expect(UsageCostFormat.usd(12.3456, 'ko'), r'$12.35');
    expect(UsageCostFormat.usd(1234.5, 'en'), r'$1,234.50');
  });

  test('1달러 미만은 넷째 자리까지, 끝 0 은 둘째 자리까지', () {
    expect(UsageCostFormat.usd(0.0123, 'ko'), r'$0.0123');
    expect(UsageCostFormat.usd(0.5, 'ko'), r'$0.50');
    expect(UsageCostFormat.usd(0.12345, 'ja'), r'$0.1235');
  });

  test('0 과 아주 작은 값', () {
    expect(UsageCostFormat.usd(0, 'ko'), r'$0.00');
    expect(UsageCostFormat.usd(0.00004, 'ko'), r'<$0.0001');
  });

  test('부호 붙은 차이', () {
    expect(UsageCostFormat.signedUsd(0.25, 'ko'), r'+$0.25');
    expect(UsageCostFormat.signedUsd(-1.5, 'ko'), r'−$1.50');
    expect(UsageCostFormat.signedUsd(0, 'ko'), r'$0.00');
  });
}
