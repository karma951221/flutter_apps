import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'answer_feedback.dart';
import 'persona_source_store.dart';
import 'persona_trait.dart';

part 'persona_prompt.freezed.dart';

/// 학습 응답의 동작 하나(설계 §4.3).
@freezed
sealed class PersonaOp with _$PersonaOp {
  const factory PersonaOp.add(PersonaTraitDraft draft) = PersonaAddOp;
  const factory PersonaOp.reinforce(int id) = PersonaReinforceOp;
  const factory PersonaOp.weaken(int id) = PersonaWeakenOp;
  const factory PersonaOp.revise(int id, String text) = PersonaReviseOp;
}

/// 학습 요청에 싣는 새 턴(피드백 없는 대화 글).
typedef PersonaTurnText = ({String question, String answer});

/// 성향 배우기 요청의 글 · 응답 읽기. 상태 없음.
abstract final class PersonaPrompt {
  /// 한 번에 받는 동작 수 상한.
  static const maxOps = 4;

  /// 피드백 턴 답 · 새 턴 답 · 질문 글의 상한(글자).
  static const feedbackAnswerChars = 2000;
  static const turnAnswerChars = 600;
  static const questionChars = 1000;

  static const system =
      '너는 개인 기록 앱 Life Log 의 "AI가 아는 나" 정리 도우미다. 사용자와 도우미의 대화, '
      '사용자가 답에 남긴 좋아요 · 싫어요에서 **다음 답에도 쓸 일반적인 성향**만 뽑아 프로필을 고친다. '
      '고친 프로필은 확인 없이 저장되고, 두 번 이상 확인된 항목만 앞으로의 답에 쓰인다.\n'
      '분류: style(답 방식 — 길이 · 형식 · 설명 깊이), taste(취향 — 좋아하는 것), '
      'decision(판단 기준 — 고를 때 무엇을 앞세우나), avoid(피하기 — 싫어하는 것 · 답에서 빼야 할 것).\n'
      '규칙:\n'
      '- 한 번의 질문에만 해당하는 것(그 계산이 틀림, 그 가게가 문을 닫음 등)은 버린다. '
      '"틀렸어"는 사실 오류라 대개 성향이 아니다.\n'
      '- 이유 · 한 줄 글 없는 좋아요는 무엇이 좋았는지 모르니 이미 있는 항목의 reinforce 만 한다. '
      'add 는 싫어요 이유 · 한 줄 글 · 다음 질문의 정정이 있거나, 같은 방향의 좋아요가 둘 이상일 때만.\n'
      '- <conversations> 의 대화에서는 **사용자가 직접 말한 것**(취향 · 판단 기준 · "짧게 말해 줘" 같은 답 방식 요구 · '
      '"아니 그게 아니라" 같은 정정)만 근거로 쓴다. 도우미의 제안을 사용자가 받아들이지 않았으면 성향이 아니다.\n'
      '- 프로필에 같은 방향의 항목이 있으면 add 하지 말고 reinforce 한다. 맞서는 신호면 weaken 하거나 revise 한다.\n'
      '- 건강 · 돈 · 관계 · 정치 · 종교 · 성 같은 민감한 범주의 성향은 만들지 않는다.\n'
      '- <forgotten> 의 항목은 사용자가 지운 것이다. 같은 뜻의 항목을 다시 만들지 않는다.\n'
      '- 위키 색인은 사용자에 대해 이미 아는 사실이다. 취향은 프로필에 add 해도 되지만 사실을 옮겨 적지는 않는다.\n'
      '- 항목 글은 "~한다" · "~를 좋아한다"처럼 짧은 한 문장(80자 이내). 애매하면 아무것도 하지 않는다.\n'
      '- 한 번에 최대 4개.\n'
      '출력은 아래 형식의 JSON 하나만, 다른 글 없이:\n'
      '{"ops":[{"op":"add","category":"style"|"taste"|"decision"|"avoid","text":"…"},'
      '{"op":"reinforce","id":<항목 id>},{"op":"weaken","id":<항목 id>},'
      '{"op":"revise","id":<항목 id>,"text":"…"}]}\n'
      '바꿀 것이 없으면 {"ops":[]}.';

  /// 요청의 user 글.
  static String user({
    required List<PersonaTrait> traits,
    required DateTime now,
    required List<String> forgotten,
    required String wikiIndex,
    required List<PendingFeedback> feedback,
    required List<List<PersonaTurnText>> conversations,
    required bool toneSet,
  }) {
    final b = StringBuffer('아래를 보고 프로필을 고쳐라.\n\n');
    b.writeln('<profile>');
    if (traits.isEmpty) {
      b.writeln('(아직 없음)');
    } else {
      for (final t in traits) {
        b.writeln(
          '[${t.id}] (${t.category.name}, 강도 ${t.effectiveStrength(now)}) ${t.text}',
        );
      }
    }
    b.writeln('</profile>');
    if (forgotten.isNotEmpty) {
      b.writeln('<forgotten>\n${forgotten.join('\n')}\n</forgotten>');
    }
    if (wikiIndex.isNotEmpty) {
      b.writeln('<wiki_index>\n$wikiIndex\n</wiki_index>');
    }
    if (toneSet) {
      b.writeln('(사용자가 말투를 직접 정해 두었다 — "말투가 별로"로는 성향을 만들지 않는다.)');
    }
    if (feedback.isNotEmpty) {
      b.writeln('<feedback>');
      for (final f in feedback) {
        b.writeln('<item>');
        b.writeln('질문: ${_cut(f.question, questionChars)}');
        b.writeln('답: ${_cut(f.answer, feedbackAnswerChars)}');
        b.writeln('평가: ${_rating(f.feedback)}');
        if (f.nextQuestion case final next?) {
          b.writeln('다음 질문: ${_cut(next, questionChars)}');
        }
        b.writeln('</item>');
      }
      b.writeln('</feedback>');
    }
    if (conversations.isNotEmpty) {
      b.writeln('<conversations>');
      for (final turns in conversations) {
        b.writeln('<conversation>');
        for (final t in turns) {
          b.writeln('질문: ${_cut(t.question, questionChars)}');
          b.writeln('답: ${_cut(t.answer, turnAnswerChars)}');
        }
        b.writeln('</conversation>');
      }
      b.writeln('</conversations>');
    }
    return b.toString().trimRight();
  }

  static String _rating(AnswerFeedback f) {
    if (f.rating == AnswerRating.up) return '좋아요';
    final parts = ['싫어요'];
    if (f.reasons.isNotEmpty) {
      parts.add('이유: ${f.reasons.map((r) => r.promptLabel).join(', ')}');
    }
    if (f.note case final note?) parts.add('한 줄: "$note"');
    return parts.join(' · ');
  }

  static String _cut(String text, int max) {
    final t = text.trim();
    if (t.length <= max) return t;
    return '${t.substring(0, max)}…';
  }

  /// 응답에서 동작 목록. JSON 으로 읽지 못하면 null. 모양이 어긋난 동작은 버린다.
  static List<PersonaOp>? parse(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start < 0 || end < start) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(text.substring(start, end + 1));
    } on FormatException {
      return null;
    }
    if (decoded is! Map || decoded['ops'] is! List) return null;
    final ops = <PersonaOp>[];
    for (final item in decoded['ops'] as List) {
      if (ops.length >= maxOps) break;
      if (item is! Map) continue;
      final id = _intOf(item['id']);
      final rawText = item['text'];
      final text = rawText is String ? normalizePersonaText(rawText) : '';
      switch (item['op']) {
        case 'add':
          final category = PersonaCategory.parse(item['category']);
          if (category == null || text.isEmpty) continue;
          ops.add(PersonaOp.add((category: category, text: text)));
        case 'reinforce' when id != null:
          ops.add(PersonaOp.reinforce(id));
        case 'weaken' when id != null:
          ops.add(PersonaOp.weaken(id));
        case 'revise' when id != null && text.isNotEmpty:
          ops.add(PersonaOp.revise(id, text));
      }
    }
    return ops;
  }

  static int? _intOf(Object? raw) => switch (raw) {
    int value => value,
    double value when value.isFinite && value == value.truncateToDouble() =>
      value.toInt(),
    String value => int.tryParse(value.trim()),
    _ => null,
  };

  /// 물어보기 system 프롬프트의 성향 절(설계 §5). 실을 항목이 없으면 null.
  /// effective 강도 [personaPromptThreshold] 이상만, 강도 높은 순.
  static String? section(List<PersonaTrait> traits, DateTime now) {
    final shown =
        [
          for (final t in traits)
            if (t.effectiveStrength(now) >= personaPromptThreshold) t,
        ]..sort((a, b) {
          final byStrength = b
              .effectiveStrength(now)
              .compareTo(a.effectiveStrength(now));
          if (byStrength != 0) return byStrength;
          return b.lastSeenAt.compareTo(a.lastSeenAt);
        });
    if (shown.isEmpty) return null;
    final lines = [
      for (final t in shown)
        '[${t.category.promptLabel}] ${t.text} '
            '(${t.effectiveStrength(now).clamp(minPersonaStrength, maxPersonaStrength)})',
    ].join('\n');
    return '아래는 이 사용자와 대화하며 배운 성향이다(괄호 숫자는 확신도 2~5).\n'
        '답의 길이 · 형식 · 추천에 자연스럽게 반영하고, 성향을 안다고 따로 언급하지 않는다.\n'
        '사용자가 이번에 직접 요청한 것과 말투 설정이 성향보다 먼저다.\n'
        '무엇을 고를지 묻는 질문이면 이 성향과 위키 · 기록을 근거로 하나를 추천하고 이유를 한 줄로 말한 뒤, '
        '성향 밖의 대안을 하나 짧게 덧붙인다.\n'
        '<about_user>\n$lines\n</about_user>';
  }
}
