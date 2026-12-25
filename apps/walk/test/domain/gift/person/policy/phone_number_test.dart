import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/person/policy/phone_number.dart';

void main() {
  const cases = {
    '010-1234-5678': ('01012345678', '010-1234-5678'),
    '+82 10-1234-5678': ('01012345678', '010-1234-5678'),
    '+82 010 1234 5678': ('01012345678', '010-1234-5678'),
    '82 10-1234-5678': ('01012345678', '010-1234-5678'),
    '0082 10 1234 5678': ('01012345678', '010-1234-5678'),
    '010-1234-5678,12': ('01012345678', '010-1234-5678'),
    '+82 2-123-4567': ('021234567', '02-123-4567'),
    '02-1234-5678': ('0212345678', '02-1234-5678'),
    '031 123 4567': ('0311234567', '031-123-4567'),
    '0505-123-4567': ('05051234567', '0505-123-4567'),
    '15881234': ('15881234', '1588-1234'),
    '+82 1588-1234': ('15881234', '1588-1234'),
    '+1 (415) 555-0100': ('+14155550100', '+14155550100'),
    '821-3456': ('8213456', '8213456'),
  };
  for (final MapEntry(key: raw, value: (stored, shown)) in cases.entries) {
    test('$raw → $stored → $shown', () {
      expect(normalizePhone(raw), stored);
      expect(formatPhone(stored), shown);
      expect(normalizePhone(shown), stored, reason: '보이는 대로 다시 저장해도 같다');
    });
  }

  test('번호로 볼 수 없으면 null', () {
    for (final raw in ['', '  ', '없음', '12', '+82', ',123']) {
      expect(normalizePhone(raw), isNull, reason: raw);
    }
  });

  test('휴대폰을 가린다', () {
    expect(isMobile('01012345678'), isTrue);
    expect(isMobile('0111234567'), isTrue);
    expect(isMobile('0212345678'), isFalse);
    expect(isMobile('01512345678'), isFalse);
  });
}
