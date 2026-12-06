import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_fill/ai_fill_form.dart';
import 'package:walk/domain/alarm/ai_fill/alarm_form_tools.dart';
import 'package:walk/domain/alarm/entity/alarm.dart';
import 'package:walk/domain/alarm/entity/alarm_sound.dart';

void main() {
  const tools = AlarmFormTools();

  Future<AlarmFillDraft> filled(Map<String, Object?> input) async {
    final outcome = await tools.fill(input);
    return (outcome as AiFillFilled<AlarmFillDraft>).draft;
  }

  Future<String> rejected(Map<String, Object?> input) async {
    final outcome = await tools.fill(input);
    return (outcome as AiFillRejected<AlarmFillDraft>).code;
  }

  test('이름은 fill_<기능>_form 꼴이고 스펙 이름과 같다', () {
    expect(tools.name, 'fill_alarm_form');
    expect(tools.spec.name, tools.name);
    expect(tools.chatRule, contains('list_alarms'));
  });

  group('채우기', () {
    test('시각 · 평일 · 라벨', () async {
      final draft = await filled({
        'time': '7:05',
        'days': ['mon', 'tue', 'wed', 'thu', 'FRI'],
        'label': '  출근 ',
      });
      expect((draft.hour, draft.minute), (7, 5));
      expect(draft.repeat, {Weekday.mon, Weekday.tue, Weekday.wed, Weekday.thu, Weekday.fri});
      expect(draft.label, '출근');
      expect(draft.isOneShot, isFalse);
    });

    test('요일이 없으면 한 번 알람', () async {
      final draft = await filled({'time': '23:30'});
      expect(draft.isOneShot, isTrue);
      expect(draft.label, '');
    });

    test('N분 뒤', () async {
      final draft = await filled({'after_minutes': 30});
      expect(draft.afterMinutes, 30);
      expect(draft.hour, isNull);
      expect(draft.isOneShot, isTrue);
    });

    test('라벨은 30자에서 자른다', () async {
      final draft = await filled({'time': '07:00', 'label': '가' * 40});
      expect(draft.label, '가' * 30);
    });

    test('run 은 form_ready 와 시각 · 요일을 돌려준다', () async {
      final result = await tools.run({
        'time': '06:00',
        'days': ['sat', 'sun'],
      });
      final json = jsonDecode(result.json) as Map<String, Object?>;
      expect(json['status'], 'form_ready');
      expect(json['alarm'], {
        'time': '06:00',
        'days': ['sat', 'sun'],
        'one_shot': false,
      });
      expect(result.fill, isA<AlarmFillDraft>());
    });
  });

  group('거절', () {
    test('시각이 없거나 둘 다 주면 invalid_time', () async {
      expect(await rejected({}), 'invalid_time');
      expect(await rejected({'time': '07:00', 'after_minutes': 10}), 'invalid_time');
    });

    test('시각 범위 · 꼴이 틀리면 invalid_time', () async {
      for (final t in ['24:00', '07:60', '7시', '0700', 7]) {
        expect(await rejected({'time': t}), 'invalid_time', reason: '$t');
      }
    });

    test('몇 분 뒤가 범위 밖이면 invalid_time', () async {
      for (final m in [0, -5, 1440, 1.5, '30']) {
        expect(await rejected({'after_minutes': m}), 'invalid_time', reason: '$m');
      }
    });

    test('요일 값이 틀리면 invalid_days', () async {
      expect(await rejected({'time': '07:00', 'days': 'mon'}), 'invalid_days');
      expect(
        await rejected({
          'time': '07:00',
          'days': ['mon', 'monday'],
        }),
        'invalid_days',
      );
      expect(
        await rejected({
          'after_minutes': 10,
          'days': ['mon'],
        }),
        'invalid_days',
      );
    });

    test('run 은 {"error": code}', () async {
      final result = await tools.run({'time': '25:00'});
      expect(jsonDecode(result.json), containsPair('error', 'invalid_time'));
      expect(result.fill, isNull);
    });
  });

  group('applyTo', () {
    final now = DateTime(2026, 12, 6, 8, 30, 20);
    final base = Alarm.draft().copyWith(
      label: '전',
      sound: const AlarmSound.system(),
      repeat: {Weekday.mon},
    );

    test('한 번 알람은 지금 뒤 처음 오는 그 시각', () {
      final alarm = const AlarmFillDraft(hour: 7, minute: 0).applyTo(base, now);
      expect(alarm.repeat, isEmpty);
      expect(alarm.oneShotAt, DateTime(2026, 12, 7, 7));
      expect(alarm.label, '전');
      expect(alarm.sound, const AlarmSound.system());
    });

    test('반복이면 울릴 시각 없이 요일 · 라벨', () {
      final alarm = const AlarmFillDraft(
        hour: 9,
        minute: 15,
        repeat: {Weekday.sat},
        label: '주말',
      ).applyTo(base, now);
      expect((alarm.hour, alarm.minute), (9, 15));
      expect(alarm.repeat, {Weekday.sat});
      expect(alarm.oneShotAt, isNull);
      expect(alarm.label, '주말');
    });

    test('N분 뒤는 지금 분에 더한다', () {
      final alarm = const AlarmFillDraft(afterMinutes: 30).applyTo(base, now);
      expect(alarm.repeat, isEmpty);
      expect(alarm.oneShotAt, DateTime(2026, 12, 6, 9));
      expect((alarm.hour, alarm.minute), (9, 0));
    });
  });

  test('toString 에 라벨을 찍지 않는다', () {
    const draft = AlarmFillDraft(hour: 7, minute: 0, label: '비밀 약속');
    expect(draft.toString(), isNot(contains('비밀')));
  });
}
