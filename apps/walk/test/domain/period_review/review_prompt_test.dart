import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/life_review/life_facts.dart';
import 'package:walk/domain/period_review/period_review.dart';
import 'package:walk/domain/period_review/review_period.dart';
import 'package:walk/domain/period_review/review_prompt.dart';
import 'package:walk/domain/period_review/review_stats.dart';

import '../../support/life_facts_fixtures.dart';

final _week = ReviewPeriod.weekOf(DateTime(2026, 12, 14));
final _entries = [
  lifeEntry('id-a', DateTime(2026, 12, 14, 21), body: '첫 일기', place: '망원동'),
  lifeEntry('id-b', DateTime(2026, 12, 16, 22), body: '둘째 일기'),
  lifeEntry('id-c', DateTime(2026, 12, 15, 8)),
];
final _stats = ReviewStats.of(
  _week,
  LifeFacts(from: _week.start, to: _week.end, entries: _entries),
);

void main() {
  test('빈 일기는 보내지 않고 시각 순으로, 넘치면 최근 것만', () {
    expect(ReviewPrompt.pick(_entries).map((e) => e.id), ['id-a', 'id-b']);
    final many = [
      for (var i = 0; i < 70; i++)
        lifeEntry(
          'x$i',
          DateTime(2026, 12, 14).add(Duration(hours: i)),
          body: 'b',
        ),
    ];
    final picked = ReviewPrompt.pick(many);
    expect(picked, hasLength(ReviewPrompt.maxEntries));
    expect(picked.first.id, 'x10');
  });

  test('user 글은 짧은 id 로 일기를 싣는다', () {
    final user = ReviewPrompt.user(_stats, ReviewPrompt.pick(_entries));
    expect(user, contains('e1 · 2026-12-14 (Mon) 21:00 · 망원동: 첫 일기'));
    expect(user, contains('e2 · 2026-12-16 (Wed) 22:00: 둘째 일기'));
    expect(user, contains('일기: 3편'));
  });

  test('parse — 짧은 id 를 실제 id 로, 모르는 id 는 칩에서만 뺀다', () {
    final sent = ReviewPrompt.pick(_entries);
    final review = ReviewPrompt.parse(
      '{"headline":" 조용한 한 주 ","paragraphs":['
      '{"text":"망원동에서 저녁.","entry_ids":["e1","e9","e1"]},'
      '{"text":"  "},'
      '{"text":"늦게 잤다.","entry_ids":"e2"}],'
      '"question":"다음 주엔 일찍?"}',
      stats: _stats,
      sent: sent,
      model: 'm',
      now: DateTime(2026, 12, 21),
    )!;
    expect(review.headline, '조용한 한 주');
    expect(review.paragraphs.map((p) => p.text), ['망원동에서 저녁.', '늦게 잤다.']);
    expect(review.paragraphs.first.entryIds, ['id-a']);
    expect(review.paragraphs.last.entryIds, isEmpty);
    expect(review.question, '다음 주엔 일찍?');
    expect(review.period, _week);
  });

  test('제목 · 문단이 없거나 JSON 이 아니면 null', () {
    PeriodReview? parse(String t) => ReviewPrompt.parse(
      t,
      stats: _stats,
      sent: const [],
      model: 'm',
      now: DateTime(2026, 12, 21),
    );
    expect(parse('글만'), isNull);
    expect(parse('{"headline":"","paragraphs":[{"text":"a"}]}'), isNull);
    expect(parse('{"headline":"h","paragraphs":[]}'), isNull);
  });

  test('저장 JSON 왕복', () {
    final r = PeriodReview(
      period: _week,
      headline: 'h',
      paragraphs: const [
        ReviewParagraph(text: 't', entryIds: ['a']),
      ],
      question: 'q',
      model: 'm',
      createdAt: DateTime(2026, 12, 21, 9),
    );
    final back = PeriodReview.fromJson(r.toJson())!;
    expect(back.period, _week);
    expect(back.paragraphs.single.entryIds, ['a']);
    expect(back.question, 'q');
    expect(back.plainText, 'h\n\nt\n\nq');
  });
}
