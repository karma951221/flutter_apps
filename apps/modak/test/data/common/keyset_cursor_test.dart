import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/data/common/keyset_cursor.dart';

void main() {
  test('encode → decode 가 마이크로초까지 같다', () {
    final cursor = KeysetCursor(
      at: DateTime.utc(2026, 11, 22, 9, 0, 0, 123, 456),
      id: 'g1',
    );

    expect(KeysetCursor.decode(cursor.encode()), cursor);
  });

  test('현지 시각을 넣어도 UTC 로 보존한다', () {
    final local = DateTime(2026, 11, 22, 18);
    final cursor = KeysetCursor(at: local, id: 'x');

    expect(cursor.at.isUtc, isTrue);
    expect(KeysetCursor.decode(cursor.encode())!.at, local.toUtc());
  });

  test('null · 빈 문자열은 첫 페이지(null)', () {
    expect(KeysetCursor.decode(null), isNull);
    expect(KeysetCursor.decode(''), isNull);
  });

  test('깨진 커서는 주어진 코드의 Failure 를 던진다', () {
    expect(
      () => KeysetCursor.decode(
        'not-a-cursor!!',
        invalidCode: FailureCode.messageCursorInvalid,
      ),
      throwsA(
        isA<Failure>().having(
          (f) => f.failureCode,
          'failureCode',
          FailureCode.messageCursorInvalid,
        ),
      ),
    );
  });

  test('olderThanFilter 는 (시각, id) 복합 비교', () {
    final cursor = KeysetCursor(at: DateTime.utc(2026, 1, 1), id: 'g1');

    expect(
      cursor.olderThanFilter('created_at'),
      'created_at.lt.2026-01-01T00:00:00.000Z,'
      'and(created_at.eq.2026-01-01T00:00:00.000Z,id.lt.g1)',
    );
  });

  group('page', () {
    List<Map<String, dynamic>> rows(int n) => [
      for (var i = 0; i < n; i++)
        {'id': 'r$i', 'at': DateTime.utc(2026, 1, 1, 0, 0, 60 - i)},
    ];

    CursorPage<Map<String, dynamic>> pageOf(int n) => KeysetCursor.page(
      rows(n),
      limit: 2,
      map: (row) => row,
      cursorOf: (row) =>
          KeysetCursor(at: row['at'] as DateTime, id: row['id'] as String),
    );

    test('limit + 1 개면 limit 개만 돌려주고 마지막 항목으로 다음 커서', () {
      final page = pageOf(3);

      expect(page.items.map((r) => r['id']), ['r0', 'r1']);
      expect(KeysetCursor.decode(page.nextCursor)!.id, 'r1');
    });

    test('limit 개 이하면 다음 커서가 없다', () {
      expect(pageOf(2).nextCursor, isNull);
      expect(pageOf(0).items, isEmpty);
    });
  });
}
