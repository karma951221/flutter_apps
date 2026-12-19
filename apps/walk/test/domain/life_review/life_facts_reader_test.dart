import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/life_review/life_facts_reader.dart';

void main() {
  group('parseVisitedStays', () {
    test('날짜 · 시각을 로컬 DateTime 으로, 자정 넘긴 머묾은 end_date 로', () {
      final stays = parseVisitedStays(
        jsonEncode({
          'stays': [
            {
              'date': '2026-12-19',
              'start': '23:10',
              'end': '00:40',
              'end_date': '2026-12-20',
              'minutes': 90,
              'place': null,
            },
            {
              'date': '2026-12-19',
              'start': '09:00',
              'end': '12:30',
              'minutes': 210,
              'place': ' 회사 ',
            },
          ],
          'recording': 'on',
        }),
      )!;
      expect(stays.first.start, DateTime(2026, 12, 19, 9));
      expect(stays.first.place, '회사');
      expect(stays.last.end, DateTime(2026, 12, 20, 0, 40));
      expect(stays.last.place, isNull);
      expect(stays.last.duration, const Duration(minutes: 90));
    });

    test('오류 결과(위치 기록 없음)는 null', () {
      expect(
        parseVisitedStays(jsonEncode({'error': 'location_not_recorded'})),
        isNull,
      );
    });

    test('깨진 칸은 건너뛴다', () {
      final stays = parseVisitedStays(
        jsonEncode({
          'stays': [
            {'date': '2026-12-19', 'start': 'x', 'end': '10:00'},
            {'date': '2026-12-19', 'start': '09:00', 'end': '10:00'},
            'nope',
          ],
        }),
      )!;
      expect(stays, hasLength(1));
    });
  });
}
