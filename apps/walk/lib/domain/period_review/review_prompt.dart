import '../diary/entity/diary_entry.dart';
import '../life_review/life_prompt.dart';
import 'period_review.dart';
import 'review_period.dart';
import 'review_stats.dart';

/// 돌아보기 글 요청(후보 문서 §10). 순수 함수. 일기 id 는 짧은 `e1`… 로 보내고 파싱에서 되돌린다.
abstract final class ReviewPrompt {
  /// 보내는 일기 수 상한 — 넘으면 최근 것부터.
  static const maxEntries = 60;

  /// 일기 한 편의 글자 상한.
  static const entryChars = 600;
  static const maxParagraphs = 4;

  /// 보낼 일기(최근 [maxEntries] 편, 시각 오름차순).
  static List<DiaryEntry> pick(List<DiaryEntry> entries) {
    final withBody = [
      for (final e in entries)
        if (e.body.trim().isNotEmpty) e,
    ]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    return withBody.length <= maxEntries
        ? withBody
        : withBody.sublist(withBody.length - maxEntries);
  }

  static String system(ReviewKind kind, String? locale) {
    final unit = kind == ReviewKind.week ? '한 주' : '한 달';
    return [
      '너는 사용자의 개인 기록 앱 Life Log 의 돌아보기 도우미다.',
      '앱이 센 $unit의 숫자와 그 기간 일기로, 사용자가 $unit을 돌아보는 짧은 글을 쓴다.',
      '- 2인칭이 아니라 다정한 관찰자의 말투로, 사용자를 평가하거나 훈계하지 않는다.',
      '- 일기와 숫자에 없는 일(사람 · 장소 · 감정)을 지어내지 않는다.',
      '- 숫자는 쓰지 않는다 — 숫자는 화면의 그래프가 보여 준다. "자주" · "평소보다" 처럼 말로만.',
      '- 문단은 1~$maxParagraphs개, 합쳐서 4~6문장. 문단마다 근거가 된 일기 id 를 단다(없으면 빈 목록).',
      '- question 은 다음 기간에 이어 볼 것 한 줄(없으면 null).',
      '- 언어: ${LifePrompt.languageName(locale)}.',
      '답은 JSON 하나만: {"headline":"<한 줄 제목>","paragraphs":[{"text":"<문단>","entry_ids":["e1"]}],"question":"<한 줄 또는 null>"}',
    ].join('\n');
  }

  static String user(ReviewStats stats, List<DiaryEntry> entries) {
    final p = stats.period;
    final lines = <String>[
      '기간: ${LifePrompt.dayWithWeekday(p.start)} ~ ${LifePrompt.dayWithWeekday(p.end)}',
      '숫자(글에 쓰지 말 것):',
      if (stats.hasSteps)
        '- 걸음: 하루 평균 ${LifePrompt.count(stats.averageSteps)}보'
            '${stats.stepGoal > 0 ? ', 목표 달성 ${stats.goalDays}/${p.days}일' : ''}',
      if (stats.averageWakeMinutes != null)
        '- 기상: ${stats.wakes.length}일, 평균 ${_hm(stats.averageWakeMinutes!)}, 스누즈 ${stats.snoozes}번',
      if (stats.places.isNotEmpty)
        '- 자주 머문 곳: ${stats.places.map((x) => '${x.name} ${x.days}일').join(', ')}',
      '- 일기: ${stats.entryCount}편',
      '',
      '일기:',
      if (entries.isEmpty) '(없음)',
      for (var i = 0; i < entries.length; i++)
        'e${i + 1} · ${LifePrompt.dayWithWeekday(entries[i].occurredAt)} '
            '${LifePrompt.time(entries[i].occurredAt)}'
            '${_place(entries[i])}: ${LifePrompt.clip(entries[i].body, entryChars)}',
      '',
    ];
    return lines.join('\n');
  }

  static String _place(DiaryEntry e) {
    final name = e.location?.placeName?.trim();
    return name == null || name.isEmpty ? '' : ' · $name';
  }

  static String _hm(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  /// 모르는 일기 id 는 칩에서만 뺀다(글은 남긴다). 제목 · 문단이 없으면 null.
  static PeriodReview? parse(
    String text, {
    required ReviewStats stats,
    required List<DiaryEntry> sent,
    required String model,
    required DateTime now,
  }) {
    final json = LifePrompt.jsonObject(text);
    if (json == null) return null;
    final headline = json['headline'];
    final paragraphs = json['paragraphs'];
    if (headline is! String || headline.trim().isEmpty || paragraphs is! List) {
      return null;
    }
    final ids = {for (var i = 0; i < sent.length; i++) 'e${i + 1}': sent[i].id};
    final out = <ReviewParagraph>[];
    for (final p in paragraphs) {
      if (p is! Map) continue;
      final t = p['text'];
      if (t is! String || t.trim().isEmpty) continue;
      final refs = p['entry_ids'];
      out.add(
        ReviewParagraph(
          text: t.trim(),
          entryIds: refs is List
              ? {
                  for (final r in refs)
                    if (r is String && ids.containsKey(r)) ids[r]!,
                }.toList()
              : const [],
        ),
      );
      if (out.length == maxParagraphs) break;
    }
    if (out.isEmpty) return null;
    final q = json['question'];
    return PeriodReview(
      period: stats.period,
      headline: headline.trim(),
      paragraphs: out,
      question: q is String && q.trim().isNotEmpty ? q.trim() : null,
      model: model,
      createdAt: now,
    );
  }
}
