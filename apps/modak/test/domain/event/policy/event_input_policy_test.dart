import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/domain/event/entity/event_draft.dart';
import 'package:modak/domain/event/policy/event_input_policy.dart';

import '../../../support/fakes.dart';

final _now = DateTime(2026, 11, 22, 12);

EventDraft _draft({
  String title = '한강 저녁 러닝',
  String? description,
  DateTime? startsAt,
  String place = '망원 한강공원',
  int? capacity,
}) => EventDraft(
  title: title,
  description: description,
  startsAt: startsAt ?? _now.add(const Duration(days: 1)),
  place: place,
  capacity: capacity,
);

void main() {
  final policy = EventInputPolicy(FixedClock(_now));

  test('앞뒤 공백을 지우고 빈 설명은 null', () {
    final draft = valueOf(
      policy.normalize(
        _draft(title: ' 한강 저녁 러닝 ', description: '  ', place: ' 망원 한강공원 '),
      ),
    );

    expect(draft, _draft());
  });

  group('시각', () {
    test('지금부터 정확히 10분 뒤는 된다', () {
      expect(
        codeOf(
          policy.normalize(
            _draft(startsAt: _now.add(const Duration(minutes: 10))),
          ),
        ),
        isNull,
      );
    });

    test('10분이 안 되거나 지난 시각은 eventStartsTooSoon', () {
      for (final startsAt in [
        _now.add(const Duration(minutes: 9, seconds: 59)),
        _now.subtract(const Duration(hours: 1)),
      ]) {
        expect(
          codeOf(policy.normalize(_draft(startsAt: startsAt))),
          FailureCode.eventStartsTooSoon,
        );
      }
    });

    test('Clock 을 따른다 — 시계가 가면 같은 입력이 거부된다', () {
      final clock = FixedClock(_now);
      final moving = EventInputPolicy(clock);
      final draft = _draft(startsAt: _now.add(const Duration(minutes: 30)));

      expect(codeOf(moving.normalize(draft)), isNull);
      clock.value = _now.add(const Duration(minutes: 25));
      expect(codeOf(moving.normalize(draft)), FailureCode.eventStartsTooSoon);
    });
  });

  test('제목 2~40자', () {
    expect(codeOf(policy.normalize(_draft(title: 'ab'))), isNull);
    for (final title in ['a', 'a' * 41]) {
      expect(
        codeOf(policy.normalize(_draft(title: title))),
        FailureCode.eventTitleLength,
      );
    }
  });

  test('설명 501자는 eventDescriptionTooLong', () {
    expect(
      codeOf(policy.normalize(_draft(description: 'a' * 501))),
      FailureCode.eventDescriptionTooLong,
    );
  });

  test('곳이 비거나 61자면 eventPlaceLength', () {
    for (final place in [' ', 'a' * 61]) {
      expect(
        codeOf(policy.normalize(_draft(place: place))),
        FailureCode.eventPlaceLength,
      );
    }
  });

  test('정원은 없거나 2~100', () {
    expect(codeOf(policy.normalize(_draft())), isNull);
    expect(codeOf(policy.normalize(_draft(capacity: 2))), isNull);
    expect(codeOf(policy.normalize(_draft(capacity: 100))), isNull);
    for (final capacity in [1, 101]) {
      expect(
        codeOf(policy.normalize(_draft(capacity: capacity))),
        FailureCode.eventCapacityInvalid,
      );
    }
  });
}
