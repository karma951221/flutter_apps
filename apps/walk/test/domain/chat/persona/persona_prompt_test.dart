import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/persona/answer_feedback.dart';
import 'package:walk/domain/chat/persona/persona_prompt.dart';
import 'package:walk/domain/chat/persona/persona_trait.dart';

PersonaTrait _t(int id, String text, int strength, {DateTime? seen}) =>
    PersonaTrait(
      id: id,
      category: PersonaCategory.taste,
      text: text,
      strength: strength,
      evidenceCount: strength,
      createdAt: DateTime(2026, 12, 1),
      lastSeenAt: seen ?? DateTime(2026, 12, 18),
    );

void main() {
  final now = DateTime(2026, 12, 19);

  group('parse', () {
    test('네 동작을 읽고 모양이 어긋난 것은 버린다', () {
      final ops = PersonaPrompt.parse(
        '설명 {"ops":['
        '{"op":"add","category":"style","text":"  짧게\\n답한다 "},'
        '{"op":"add","category":"모름","text":"x"},'
        '{"op":"add","category":"taste","text":""},'
        '{"op":"reinforce","id":"3"},'
        '{"op":"weaken","id":4.0},'
        '{"op":"revise","id":5,"text":"고친 글"},'
        '{"op":"revise","id":6}'
        ']} 끝',
      );
      expect(ops, [
        const PersonaOp.add((category: PersonaCategory.style, text: '짧게 답한다')),
        const PersonaOp.reinforce(3),
        const PersonaOp.weaken(4),
        const PersonaOp.revise(5, '고친 글'),
      ]);
    });

    test('최대 4개, JSON 이 아니면 null', () {
      final many = List.filled(6, '{"op":"reinforce","id":1}').join(',');
      expect(PersonaPrompt.parse('{"ops":[$many]}'), hasLength(4));
      expect(PersonaPrompt.parse('모르겠어요'), isNull);
      expect(PersonaPrompt.parse('{"candidates":[]}'), isNull);
      expect(PersonaPrompt.parse('{"ops":[]}'), isEmpty);
    });

    test('80자를 넘는 글은 자른다', () {
      final long = 'ㄱ' * 100;
      final ops = PersonaPrompt.parse(
        '{"ops":[{"op":"add","category":"avoid","text":"$long"}]}',
      )!;
      final add = ops.single as PersonaAddOp;
      expect(add.draft.text.runes.length, maxPersonaTraitChars);
    });
  });

  group('section', () {
    test('effective 강도 2 이상만, 강도 높은 순으로 싣는다', () {
      final section = PersonaPrompt.section([
        _t(1, '한 번뿐', 1),
        _t(2, '국물 요리', 2),
        _t(3, '매운 음식', 4),
        // 저장 강도 3 이지만 125일 지나 effective 1.
        _t(4, '오래된 취향', 3, seen: now.subtract(const Duration(days: 125))),
      ], now)!;
      expect(section, contains('<about_user>'));
      expect(section, isNot(contains('한 번뿐')));
      expect(section, isNot(contains('오래된 취향')));
      expect(section.indexOf('매운 음식'), lessThan(section.indexOf('국물 요리')));
      expect(section, contains('[취향] 매운 음식 (4)'));
      expect(section, contains('하나를 추천'));
      expect(section, contains('말투 설정이 성향보다 먼저'));
    });

    test('실을 항목이 없으면 null', () {
      expect(PersonaPrompt.section([], now), isNull);
      expect(PersonaPrompt.section([_t(1, 'a', 1)], now), isNull);
    });
  });

  test('user 글 — 좋아요는 이유 없이, 피드백 · 대화가 없으면 그 절이 없다', () {
    final text = PersonaPrompt.user(
      traits: const [],
      now: now,
      forgotten: const [],
      wikiIndex: '',
      feedback: [
        (
          conversationId: 'c',
          seq: 1,
          question: 'q',
          answer: 'a',
          feedback: AnswerFeedback(
            rating: AnswerRating.up,
            ratedAt: DateTime(2026, 12, 18),
          ),
          nextQuestion: null,
        ),
      ],
      conversations: const [],
      toneSet: false,
    );
    expect(text, contains('평가: 좋아요'));
    expect(text, contains('(아직 없음)'));
    expect(text, isNot(contains('<conversations>')));
    expect(text, isNot(contains('<forgotten>')));
    expect(text, isNot(contains('다음 질문')));
  });

  test('decayedStrength — 60일마다 1씩', () {
    final seen = DateTime(2026, 1, 1);
    expect(decayedStrength(3, seen, seen.add(const Duration(days: 59))), 3);
    expect(decayedStrength(3, seen, seen.add(const Duration(days: 60))), 2);
    expect(decayedStrength(3, seen, seen.add(const Duration(days: 180))), 0);
  });

  test('normalizeFeedbackNote · toString 에 글이 없다', () {
    expect(normalizeFeedbackNote('  \n '), isNull);
    expect(normalizeFeedbackNote(' 짧게\n해 '), '짧게 해');
    final f = AnswerFeedback(
      rating: AnswerRating.down,
      note: '비밀 글',
      ratedAt: DateTime(2026),
    );
    expect(f.toString(), isNot(contains('비밀 글')));
    expect(_t(1, '비밀 취향', 2).toString(), isNot(contains('비밀 취향')));
  });
}
