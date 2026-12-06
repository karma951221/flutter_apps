import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/tool/event_form_tools.dart';
import 'package:walk/domain/chat/tool/tool_result.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/domain/schedule/entity/schedule_event.dart';
import 'package:walk/domain/schedule/usecase/schedule_use_case.dart';

import '../../../support/schedule_fakes.dart';

class _UseCase extends Mock implements ScheduleUseCase {}

/// 채운 일정 작성 내용. 채우지 않았으면 null.
EventContent? contentOf(ToolResult r) => switch (r.fill) {
  final EventFillDraft d => d.content,
  _ => null,
};

void main() {
  late _UseCase useCase;
  late FakeSchedulePreferences prefs;
  late EventFormTools tools;

  setUp(() {
    useCase = _UseCase();
    prefs = FakeSchedulePreferences();
    when(() => useCase.categories()).thenAnswer(
      (_) async => [
        defaultCategory,
        eventCategory('work', name: '업무'),
        eventCategory('fam', name: 'Family', visible: false),
      ],
    );
    tools = EventFormTools(useCase, prefs);
  });

  Future<ToolResult> run(Map<String, Object?> input) => tools.run(input);

  Future<EventContent> ok(Map<String, Object?> input) async {
    final r = await run(input);
    expect(r.isError, isFalse, reason: r.json);
    expect(contentOf(r), isNotNull);
    return contentOf(r)!;
  }

  Future<String> error(Map<String, Object?> input) async {
    final r = await run(input);
    expect(r.isError, isTrue);
    expect(contentOf(r), isNull);
    expect(r.summary?.kind, ChatToolKind.fillForm);
    return (jsonDecode(r.json) as Map<String, Object?>)['error']! as String;
  }

  test('정의 이름은 fill_event_form, 제목 · 날짜가 필수', () {
    expect(EventFormTools.toolName, 'fill_event_form');
    expect(EventFormTools.toolSpec.name, 'fill_event_form');
    expect(EventFormTools.toolSpec.parameters['required'], ['title', 'date']);
    expect(chatToolKindOf('fill_event_form'), ChatToolKind.fillForm);
  });

  test('시각 일정 — 벽시계 시작 · 끝, 장소 · 메모, 결과는 저장 전이라고 알린다', () async {
    final r = await run({
      'title': ' 저녁 약속 ',
      'date': '2026-12-01',
      'start': '19:00',
      'end': '21:30',
      'place': '강남',
      'note': '예약 7시',
    });
    expect(r.isError, isFalse, reason: r.json);
    final c = contentOf(r)!;
    expect(c.title, '저녁 약속');
    expect(c.allDay, isFalse);
    expect(c.start, DateTime(2026, 12, 1, 19));
    expect(c.end, DateTime(2026, 12, 1, 21, 30));
    expect(c.place, '강남');
    expect(c.note, '예약 7시');
    expect(c.categoryId, kDefaultCategoryId);
    final json = jsonDecode(r.json) as Map<String, Object?>;
    expect(json['status'], 'form_ready');
    expect(json['hint'], contains('저장되지 않았다'));
    expect(json['event'], {
      'title': '저녁 약속',
      'date': '2026-12-01',
      'all_day': false,
      'start': '19:00',
      'end_date': '2026-12-01',
      'end': '21:30',
      'reminder_minutes': 10,
    });
    expect(json.containsKey('category_matched'), isFalse);
    expect(r.summary, const ToolSummary(kind: ChatToolKind.fillForm, count: 1));
  });

  test('끝이 없으면 1시간, 알림이 없으면 시각 일정 기본 알림', () async {
    prefs.defaultTimedReminder = 30;
    final c = await ok({'title': '치과', 'date': '2026-12-02', 'start': '9:05'});
    expect(c.start, DateTime(2026, 12, 2, 9, 5));
    expect(c.end, DateTime(2026, 12, 2, 10, 5));
    expect(c.reminders, [30]);
  });

  test('기본 알림이 없음이면 알림 없이', () async {
    prefs.defaultTimedReminder = null;
    final c = await ok({'title': '치과', 'date': '2026-12-02', 'start': '09:00'});
    expect(c.reminders, isEmpty);
  });

  test('reminder_minutes 를 그대로 — 시각 일정', () async {
    final c = await ok({
      'title': '회의',
      'date': '2026-12-02',
      'start': '14:00',
      'reminder_minutes': 60,
    });
    expect(c.reminders, [60]);
  });

  test('끝이 시작보다 이르고 end_date 가 없으면 다음 날(자정 넘김)', () async {
    final c = await ok({
      'title': '송년회',
      'date': '2026-12-31',
      'start': '22:00',
      'end': '01:00',
    });
    expect(c.end, DateTime(2027, 1, 1, 1));
  });

  test('end_date 가 시작 날과 같고 end 가 없으면 기본 1시간', () async {
    final c = await ok({
      'title': '회의',
      'date': '2026-12-01',
      'start': '15:00',
      'end_date': '2026-12-01',
    });
    expect(c.start, DateTime(2026, 12, 1, 15));
    expect(c.end, DateTime(2026, 12, 1, 16));
  });

  test('end_date 가 있는 여러 날 시각 일정', () async {
    final c = await ok({
      'title': '출장',
      'date': '2026-12-03',
      'start': '08:00',
      'end_date': '2026-12-05',
      'end': '18:00',
    });
    expect(c.start, DateTime(2026, 12, 3, 8));
    expect(c.end, DateTime(2026, 12, 5, 18));
  });

  test('종일 — 날짜만, 기본 종일 알림', () async {
    prefs.defaultAllDayReminder = 1440;
    final c = await ok({
      'title': '엄마 생신',
      'date': '2026-12-10',
      'all_day': true,
      'start': '10:00',
    });
    expect(c.allDay, isTrue);
    expect(c.start, DateTime(2026, 12, 10));
    expect(c.end, DateTime(2026, 12, 10));
    expect(c.reminders, [1440]);
  });

  test('시작 시각이 없으면 종일로 본다', () async {
    final c = await ok({'title': '이사', 'date': '2026-12-12'});
    expect(c.allDay, isTrue);
    expect(c.end, DateTime(2026, 12, 12));
  });

  test('여러 날 종일 — end_date 가 마지막 날(포함), 알림은 하루 단위로 내린다', () async {
    final c = await ok({
      'title': '제주 여행',
      'date': '2026-12-20',
      'end_date': '2026-12-23',
      'all_day': true,
      'reminder_minutes': 3000,
    });
    expect(c.start, DateTime(2026, 12, 20));
    expect(c.end, DateTime(2026, 12, 23));
    expect(c.reminders, [2880]);
  });

  test('분류 이름을 대소문자 · 공백 무시로 맞춘다(숨긴 분류 포함)', () async {
    var r = await run({'title': 'a', 'date': '2026-12-01', 'category': ' 업무 '});
    expect(contentOf(r)!.categoryId, 'work');
    expect((jsonDecode(r.json) as Map)['category_matched'], isTrue);

    r = await run({'title': 'a', 'date': '2026-12-01', 'category': 'family'});
    expect(contentOf(r)!.categoryId, 'fam');
  });

  test('모르는 분류는 기본 분류, 결과에 category_matched false', () async {
    final r = await run({'title': 'a', 'date': '2026-12-01', 'category': '취미'});
    expect(contentOf(r)!.categoryId, kDefaultCategoryId);
    final json = jsonDecode(r.json) as Map<String, Object?>;
    expect(json['category_matched'], isFalse);
    // 분류 이름 목록은 보내지 않는다.
    expect(r.json, isNot(contains('업무')));
  });

  test('분류를 읽지 못해도 기본 분류로 채운다', () async {
    when(() => useCase.categories()).thenThrow(StateError('db'));
    final r = await run({'title': 'a', 'date': '2026-12-01', 'category': '업무'});
    expect(r.isError, isFalse);
    expect(contentOf(r)!.categoryId, kDefaultCategoryId);
  });

  test('제목 · 장소 · 메모는 글자 제한에서 자른다', () async {
    final c = await ok({
      'title': '가' * 80,
      'date': '2026-12-01',
      'place': '나' * 70,
      'note': '다' * 1200,
    });
    expect(c.title.length, kEventTitleMax);
    expect(c.place.length, kEventPlaceMax);
    expect(c.note.length, kEventNoteMax);
  });

  group('오류', () {
    test('제목이 없거나 비면 invalid_title', () async {
      expect(await error({'date': '2026-12-01'}), 'invalid_title');
      expect(
        await error({'title': '  ', 'date': '2026-12-01'}),
        'invalid_title',
      );
    });

    test('날짜가 틀리면 invalid_date', () async {
      expect(await error({'title': 'a'}), 'invalid_date');
      expect(await error({'title': 'a', 'date': '2026-02-30'}), 'invalid_date');
      expect(await error({'title': 'a', 'date': '12월 1일'}), 'invalid_date');
      expect(
        await error({'title': 'a', 'date': '2026-12-01', 'end_date': 'x'}),
        'invalid_date',
      );
    });

    test('시각이 틀리면 invalid_time', () async {
      expect(
        await error({'title': 'a', 'date': '2026-12-01', 'start': '25:00'}),
        'invalid_time',
      );
      expect(
        await error({'title': 'a', 'date': '2026-12-01', 'start': '7pm'}),
        'invalid_time',
      );
      expect(
        await error({
          'title': 'a',
          'date': '2026-12-01',
          'start': '10:00',
          'end': '10:60',
        }),
        'invalid_time',
      );
    });

    test('끝이 시작과 같거나, end_date 가 있는데 앞서면 invalid_range', () async {
      expect(
        await error({
          'title': 'a',
          'date': '2026-12-01',
          'start': '10:00',
          'end': '10:00',
        }),
        'invalid_range',
      );
      expect(
        await error({
          'title': 'a',
          'date': '2026-12-01',
          'start': '10:00',
          'end_date': '2026-12-01',
          'end': '09:00',
        }),
        'invalid_range',
      );
      expect(
        await error({
          'title': 'a',
          'date': '2026-12-05',
          'end_date': '2026-12-01',
          'all_day': true,
        }),
        'invalid_range',
      );
    });

    test('367일 넘게 걸치면 invalid_range', () async {
      expect(
        await error({
          'title': 'a',
          'date': '2026-01-01',
          'end_date': '2027-01-03',
          'all_day': true,
        }),
        'invalid_range',
      );
    });

    test('알림이 음수 · 정수가 아니거나 너무 크면 invalid_reminder', () async {
      for (final m in [-5, 1.5, '10', kMaxReminderMinutes + 1]) {
        expect(
          await error({
            'title': 'a',
            'date': '2026-12-01',
            'start': '10:00',
            'reminder_minutes': m,
          }),
          'invalid_reminder',
          reason: '$m',
        );
      }
    });
  });

  test('ToolResult.toString 은 폼 내용을 찍지 않는다', () async {
    final r = await run({'title': '비밀 약속', 'date': '2026-12-01'});
    expect(r.toString(), isNot(contains('비밀')));
    expect(r.toString(), contains('fill: fill_event_form'));
  });
}
