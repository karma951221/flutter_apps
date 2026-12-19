import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/day_recap/day_recap_rule.dart';

void main() {
  test('새벽 4시 전이면 어제를, 그 뒤면 오늘을 되짚는다', () {
    expect(
      DayRecapRule.targetDay(DateTime(2026, 12, 19, 3, 59)),
      DateTime(2026, 12, 18),
    );
    expect(DayRecapRule.isYesterday(DateTime(2026, 12, 19, 3, 59)), isTrue);
    expect(
      DayRecapRule.targetDay(DateTime(2026, 12, 19, 4)),
      DateTime(2026, 12, 19),
    );
    // 달 · 해 경계.
    expect(
      DayRecapRule.targetDay(DateTime(2027, 1, 1, 1)),
      DateTime(2026, 12, 31),
    );
  });

  test('카드는 저녁 8시 ~ 새벽 4시', () {
    expect(DayRecapRule.isCardTime(DateTime(2026, 12, 19, 19, 59)), isFalse);
    expect(DayRecapRule.isCardTime(DateTime(2026, 12, 19, 20)), isTrue);
    expect(DayRecapRule.isCardTime(DateTime(2026, 12, 19, 3, 59)), isTrue);
    expect(DayRecapRule.isCardTime(DateTime(2026, 12, 19, 4)), isFalse);
  });
}
