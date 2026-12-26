import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/person/policy/person_filter.dart';

void main() {
  test('이름이나 번호 일부로 찾는다', () {
    expect(matchesPersonQuery('김민수', '01012345678', '민수'), isTrue);
    expect(matchesPersonQuery('Anna', null, 'an'), isTrue);
    expect(matchesPersonQuery('김민수', '01012345678', '1234-56'), isTrue);
    expect(matchesPersonQuery('김민수', null, '1234'), isFalse);
  });

  test('글자가 섞이면 번호로 찾지 않는다', () {
    expect(matchesPersonQuery('김민수', '01012345678', '박1'), isFalse);
  });
}
