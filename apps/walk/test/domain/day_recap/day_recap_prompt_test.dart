import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/day_recap/day_recap_prompt.dart';
import 'package:walk/domain/diary/draft/draft_style.dart';
import 'package:walk/domain/life_review/life_facts.dart';
import 'package:walk/domain/walk/entity/daily_activity.dart';

import '../../support/life_facts_fixtures.dart';

final _day = DateTime(2026, 12, 19);

LifeFacts _facts() => LifeFacts(
  from: _day,
  to: _day,
  wakes: [
    WakeFact(
      at: DateTime(2026, 12, 19, 7),
      rangAt: DateTime(2026, 12, 19, 7),
      snoozes: 1,
    ),
    WakeFact(at: DateTime(2026, 12, 19, 8), skipped: true),
  ],
  stays: [
    StayFact(
      start: DateTime(2026, 12, 19, 12, 10),
      end: DateTime(2026, 12, 19, 12, 50),
      place: '역삼동 테헤란로',
    ),
    StayFact(
      start: DateTime(2026, 12, 19, 9),
      end: DateTime(2026, 12, 19, 9, 30),
    ),
  ],
  entries: [
    lifeEntry('e1', DateTime(2026, 12, 19, 10), body: '아침\n커피', place: '회사'),
  ],
  steps: [DailyActivity(date: _day, steps: 8120)],
  stepGoal: 8000,
  locationOn: true,
  stepsOn: true,
);

void main() {
  test('사실은 시간순이고 걸음은 맨 끝, 이름 없는 곳은 장소를 쓰지 않는다', () {
    expect(DayRecapPrompt.facts(_facts()), [
      '07:00 알람에 일어남, 스누즈 1번',
      '09:00~09:30(30분) 한곳에 머묾(장소 이름 모름)',
      '10:00 · 회사 에 이미 쓴 일기: 아침 커피',
      '12:10~12:50(40분) 역삼동 테헤란로 에 머묾',
      '하루 걸음 8,120보(목표 8,000보)',
    ]);
  });

  test('기록이 없으면 사실도 없다', () {
    expect(DayRecapPrompt.facts(LifeFacts(from: _day, to: _day)), isEmpty);
  });

  test('질문 user 글에 번호를 붙인다', () {
    final user = DayRecapPrompt.questionsUser(_day, ['가', '나']);
    expect(user, contains('2026-12-19 (Sat)'));
    expect(user, contains('1. 가\n2. 나'));
  });

  group('parseQuestions', () {
    test('코드 블록 안 JSON 도 읽고, 모르는 번호 · 겹친 번호 · 빈 질문은 버린다', () {
      const text =
          '```json\n{"questions":['
          '{"about":4,"text":"점심에 누구랑?"},'
          '{"about":9,"text":"없는 사실"},'
          '{"about":4,"text":"같은 사실 또"},'
          '{"about":2,"text":"  "},'
          '{"about":"1","text":"글자 번호"},'
          '{"about":1,"text":"잘 잤어요?"}]}\n```';
      final parsed = DayRecapPrompt.parseQuestions(text, 5)!;
      expect(parsed.map((q) => (q.about, q.text)), [
        (4, '점심에 누구랑?'),
        (1, '잘 잤어요?'),
      ]);
    });

    test('최대 3개', () {
      const text =
          '{"questions":[{"about":1,"text":"a"},{"about":2,"text":"b"},'
          '{"about":3,"text":"c"},{"about":4,"text":"d"}]}';
      expect(DayRecapPrompt.parseQuestions(text, 4), hasLength(3));
    });

    test('JSON 이 아니면 null, 빈 목록은 빈 목록', () {
      expect(DayRecapPrompt.parseQuestions('질문이 없어요', 3), isNull);
      expect(DayRecapPrompt.parseQuestions('{"questions": "x"}', 3), isNull);
      expect(DayRecapPrompt.parseQuestions('{"questions": []}', 3), isEmpty);
    });
  });

  test('초안 user 글에는 답한 것만, 한 줄 더는 따로', () {
    final user = DayRecapPrompt.draftUser(
      _day,
      ['사실'],
      const [
        RecapAnswer(question: 'Q1', answer: ' 친구랑 국밥 '),
        RecapAnswer(question: 'Q2', answer: ''),
      ],
      '추웠다',
    );
    expect(user, contains('질문: Q1\n답: 친구랑 국밥'));
    expect(user, isNot(contains('Q2')));
    expect(user, contains('한 줄 더: 추웠다'));
  });

  test('초안 system 은 문체 지시와 언어를 싣는다', () {
    final system = DayRecapPrompt.draftSystem(
      style: DraftStyle.fallback,
      locale: 'ja',
    );
    expect(system, contains(DraftStyle.fallback.instruction));
    expect(system, contains('일본어'));
  });

  test('실패 대체 글은 답과 한 줄 더를 줄로 잇는다', () {
    expect(
      DayRecapPrompt.fallbackBody(const [
        RecapAnswer(question: 'Q1', answer: '국밥'),
        RecapAnswer(question: 'Q2', answer: ' '),
      ], ' 추웠다 '),
      '국밥\n추웠다',
    );
  });
}
