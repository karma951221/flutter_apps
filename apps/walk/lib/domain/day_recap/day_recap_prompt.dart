import '../diary/draft/draft_style.dart';
import '../life_review/life_facts.dart';
import '../life_review/life_prompt.dart';

/// 되짚기 질문 하나. [about] 은 [DayRecapPrompt.facts] 의 번호(1부터).
final class RecapQuestion {
  const RecapQuestion({required this.about, required this.text});

  final int about;
  final String text;
}

/// 질문 하나와 사용자의 답(빈 글이면 건너뛴 것).
final class RecapAnswer {
  const RecapAnswer({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// 하루 되짚기 요청의 글(스펙 2026-11-24 §9). 순수 함수. 좌표는 [LifeFacts] 에 없어 실릴 수 없다.
abstract final class DayRecapPrompt {
  static const maxQuestions = 3;
  static const maxStays = 20;
  static const entryChars = 300;
  static const questionChars = 160;

  /// 사실 줄(번호 없음, 시간순). 질문은 이 목록의 1부터 센 번호로 사실을 가리킨다.
  static List<String> facts(LifeFacts f) {
    final timed = <(DateTime, String)>[];
    for (final w in f.wakes) {
      final rang = w.rangAt;
      if (w.skipped || rang == null) continue;
      final snooze = w.snoozes > 0 ? ', 스누즈 ${w.snoozes}번' : '';
      timed.add((rang, '${LifePrompt.time(rang)} 알람에 일어남$snooze'));
    }
    final stays = f.stays.length > maxStays
        ? f.stays.sublist(f.stays.length - maxStays)
        : f.stays;
    for (final s in stays) {
      final span =
          '${LifePrompt.time(s.start)}~${LifePrompt.time(s.end)}(${s.duration.inMinutes}분)';
      final place = s.place;
      timed.add((
        s.start,
        place == null ? '$span 한곳에 머묾(장소 이름 모름)' : '$span $place 에 머묾',
      ));
    }
    for (final e in f.entries) {
      final place = e.location?.placeName?.trim();
      final at = place == null || place.isEmpty ? '' : ' · $place';
      timed.add((
        e.occurredAt,
        '${LifePrompt.time(e.occurredAt)}$at 에 이미 쓴 일기: '
            '${LifePrompt.clip(e.body, entryChars)}',
      ));
    }
    timed.sort((a, b) => a.$1.compareTo(b.$1));
    final steps = f.totalSteps;
    return [
      for (final t in timed) t.$2,
      if (steps > 0)
        '하루 걸음 ${LifePrompt.count(steps)}보'
            '${f.stepGoal > 0 ? '(목표 ${LifePrompt.count(f.stepGoal)}보)' : ''}',
    ];
  }

  static String _numbered(List<String> facts) => [
    for (var i = 0; i < facts.length; i++) '${i + 1}. ${facts[i]}',
  ].join('\n');

  static String questionsSystem(String? locale) => [
    '너는 사용자의 개인 기록 앱 Life Log 의 하루 되짚기 도우미다.',
    '아래는 앱이 기기에서 모은 오늘 하루의 사실이다. 일기를 쓰도록 돕기 위해, 사실만으로는 알 수 없는 빈 곳을 '
        '최대 $maxQuestions개 짧게 묻는다.',
    '- 오래 머문 곳 · 평소와 다른 움직임 · 이미 쓴 일기에 빠진 감정처럼 답하면 일기가 풍부해질 것을 고른다.',
    '- 사실에 없는 일을 있었던 것처럼 묻지 않는다. 각 질문은 사실 하나를 가리킨다.',
    '- 한 질문은 한 문장, 부드러운 존댓말, ${LifePrompt.languageName(locale)}.',
    '- 묻기 어려우면 질문을 줄인다(0개도 된다).',
    '답은 JSON 하나만: {"questions":[{"about":<사실 번호>,"text":"<질문>"}]}',
  ].join('\n');

  static String questionsUser(DateTime day, List<String> facts) =>
      '날짜: ${LifePrompt.dayWithWeekday(day)}\n사실:\n${_numbered(facts)}\n';

  /// 모르는 번호 · 빈 질문은 버리고, 같은 사실을 두 번 묻지 않는다. 읽을 수 없으면 null.
  static List<RecapQuestion>? parseQuestions(String text, int factCount) {
    final json = LifePrompt.jsonObject(text);
    if (json == null) return null;
    final list = json['questions'];
    if (list is! List) return null;
    final seen = <int>{};
    final out = <RecapQuestion>[];
    for (final item in list) {
      if (item is! Map) continue;
      final about = item['about'];
      final q = item['text'];
      if (about is! int || q is! String) continue;
      if (about < 1 || about > factCount || !seen.add(about)) continue;
      final trimmed = q.trim();
      if (trimmed.isEmpty) continue;
      out.add(
        RecapQuestion(
          about: about,
          text: LifePrompt.clip(trimmed, questionChars),
        ),
      );
      if (out.length == maxQuestions) break;
    }
    return out;
  }

  static String draftSystem({required DraftStyle style, String? locale}) => [
    '너는 사용자의 개인 기록 앱 Life Log 의 일기 초안 도우미다.',
    '앱이 모은 하루의 사실과 사용자의 답으로, 사용자가 직접 쓴 것 같은 개인 일기 글을 1인칭으로 쓴다.',
    '사실과 답에 없는 일(사람 · 장소 · 음식 · 감정 · 날씨)을 지어내지 않는다. 장소 이름을 모르는 곳은 장소를 쓰지 않는다.',
    '숫자(걸음 · 시각)는 꼭 필요할 때만 자연스럽게 쓴다. 이미 쓴 일기의 문장을 되풀이하지 않는다.',
    '언어: 답과 같은 언어로, 답이 없으면 ${LifePrompt.languageName(locale)}로 쓴다.',
    '길이: 3~8문장. 제목 · 따옴표 · 설명 없이 글만 돌려준다.',
    style.instruction,
  ].join('\n');

  static String draftUser(
    DateTime day,
    List<String> facts,
    List<RecapAnswer> answers,
    String extra,
  ) {
    final answered = [
      for (final a in answers)
        if (a.answer.trim().isNotEmpty)
          '질문: ${a.question}\n답: ${a.answer.trim()}',
    ];
    final note = extra.trim();
    return [
      '날짜: ${LifePrompt.dayWithWeekday(day)}',
      '사실:',
      if (facts.isEmpty) '(앱이 모은 기록 없음)' else _numbered(facts),
      if (answered.isNotEmpty) ...['', '사용자의 답:', ...answered],
      if (note.isNotEmpty) ...['', '한 줄 더: $note'],
      '',
    ].join('\n');
  }

  /// 초안 요청이 실패했을 때 작성 화면에 넣을 글 — 사용자가 적은 것을 잃지 않는다.
  static String fallbackBody(List<RecapAnswer> answers, String extra) => [
    for (final a in answers)
      if (a.answer.trim().isNotEmpty) a.answer.trim(),
    if (extra.trim().isNotEmpty) extra.trim(),
  ].join('\n');
}
