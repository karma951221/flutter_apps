import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/schedule_trash.dart';

void main() {
  final deletedAt = DateTime(2026, 11, 1, 12);

  test('남은 날은 올림 — 지운 순간 30일, 30일이 지나면 0', () {
    expect(trashDaysLeft(deletedAt, deletedAt), 30);
    expect(trashDaysLeft(deletedAt, DateTime(2026, 11, 1, 12, 1)), 30);
    expect(trashDaysLeft(deletedAt, DateTime(2026, 11, 2, 12)), 29);
    expect(trashDaysLeft(deletedAt, DateTime(2026, 12, 1, 11, 59)), 1);
    expect(trashDaysLeft(deletedAt, DateTime(2026, 12, 1, 12)), 0);
    expect(trashDaysLeft(deletedAt, DateTime(2027)), 0);
  });

  test('시계가 뒤로 가도 30일을 넘지 않는다', () {
    expect(trashDaysLeft(deletedAt, DateTime(2026, 10, 1)), 30);
  });
}
