import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_fill/ai_fill_form.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/diary/ai_fill/diary_form_tools.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_diary_preferences.dart';

void main() {
  late FakeDiaryPreferences prefs;
  late DiaryFormTools tools;
  // 2026-11-25 수요일 10:00.
  final clock = MutableClock(DateTime(2026, 11, 25, 10));

  setUp(() {
    prefs = FakeDiaryPreferences();
    tools = DiaryFormTools(prefs, clock);
  });

  Future<DiaryFillDraft> filled(Map<String, Object?> input) async {
    final outcome = await tools.fill(input);
    return (outcome as AiFillFilled<DiaryFillDraft>).draft;
  }

  Future<String> rejected(Map<String, Object?> input) async =>
      (await tools.fill(input) as AiFillRejected).code;

  test('이름 · 스펙 · 지시 줄', () {
    expect(tools.name, 'fill_diary_form');
    expect(tools.spec.name, tools.name);
    expect(tools.spec.parameters['required'], ['body']);
    expect(tools.chatRule, contains('fill_diary_form'));
    expect(tools.chatRule, contains('fill_event_form'));
    expect(tools.chatRule, contains('올렸다고 말하지 않는다'));
  });

  test('글만 주면 지금 시각 · 지금 위치(둘 다 null)', () async {
    final d = await filled({'body': '  산책했다.  '});

    expect(d.body, '산책했다.');
    expect(d.occurredAt, isNull);
    expect(d.placeName, isNull);
    expect(d.tags, isEmpty);
  });

  test('글이 비거나 글이 아니면 invalid_body', () async {
    expect(await rejected({'body': '  '}), 'invalid_body');
    expect(await rejected({'body': 3}), 'invalid_body');
    expect(await rejected({}), 'invalid_body');
  });

  test('글은 상한에서 자른다', () async {
    final d = await filled({'body': '가' * (DiaryFormTools.bodyMax + 10)});

    expect(d.body.length, DiaryFormTools.bodyMax);
  });

  group('태그', () {
    test('정규화 · 중복 제거 · 최대 5 · 글 아닌 값은 건너뜀', () async {
      final d = await filled({
        'body': '글',
        'tags': ['#Bike', 'bike', 3, '한 강', '', 'a', 'b', 'c', 'd'],
      });

      expect(d.tags, ['bike', '한강', 'a', 'b', 'c']);
    });

    test('목록이 아니면 무시', () async {
      expect((await filled({'body': '글', 'tags': '#a #b'})).tags, isEmpty);
    });

    test('해시태그 자동 달기를 껐으면 버린다', () async {
      prefs.draftAutoTags = false;

      expect(
        (await filled({
          'body': '글',
          'tags': ['a'],
        })).tags,
        isEmpty,
      );
    });
  });

  group('날짜 · 시각', () {
    test('날짜 · 시각을 주면 그때', () async {
      final d = await filled({
        'body': '글',
        'date': '2026-11-24',
        'time': '19:05',
      });

      expect(d.occurredAt, DateTime(2026, 11, 24, 19, 5));
    });

    test('날짜만이면 그날 정오, 오늘 날짜만이면 지금(null)', () async {
      expect(
        (await filled({'body': '글', 'date': '2026-11-20'})).occurredAt,
        DateTime(2026, 11, 20, 12),
      );
      expect(
        (await filled({'body': '글', 'date': '2026-11-25'})).occurredAt,
        isNull,
      );
    });

    test('시각만이면 오늘', () async {
      expect(
        (await filled({'body': '글', 'time': '7:30'})).occurredAt,
        DateTime(2026, 11, 25, 7, 30),
      );
    });

    test('미래는 future_time · 틀린 값은 invalid_date / invalid_time', () async {
      expect(await rejected({'body': '글', 'time': '23:00'}), 'future_time');
      expect(
        await rejected({'body': '글', 'date': '2026-11-26'}),
        'future_time',
      );
      expect(await rejected({'body': '글', 'date': '어제'}), 'invalid_date');
      expect(await rejected({'body': '글', 'time': '25:00'}), 'invalid_time');
    });
  });

  test('장소 이름은 다듬어 담고, 비면 null', () async {
    expect(
      (await filled({'body': '글', 'place': ' 반포 한강공원 '})).placeName,
      '반포 한강공원',
    );
    expect((await filled({'body': '글', 'place': ' '})).placeName, isNull);
  });

  test('run: form_ready · 글 대신 길이만 돌려준다 · 초안을 싣는다', () async {
    final result = await tools.run({
      'body': '비밀스러운 하루',
      'tags': ['하루'],
    });

    final json = jsonDecode(result.json) as Map<String, Object?>;
    expect(json['status'], 'form_ready');
    expect(result.json, isNot(contains('비밀스러운')));
    expect((json['diary']! as Map)['tags'], ['하루']);
    expect(result.fill, isA<DiaryFillDraft>());
    expect(result.summary?.kind, ChatToolKind.fillForm);
  });

  test('toString 에 글 · 태그 · 장소가 없다', () {
    const d = DiaryFillDraft(body: '비밀 글', tags: ['비밀태그'], placeName: '비밀 장소');

    expect(d.toString(), isNot(contains('비밀')));
    expect(d.formName, DiaryFormTools.toolName);
  });
}
