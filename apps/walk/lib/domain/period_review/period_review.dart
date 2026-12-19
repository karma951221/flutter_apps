import 'review_period.dart';

/// 글 한 문단과 근거 일기 id(앱이 보낸 목록 안의 것만).
final class ReviewParagraph {
  const ReviewParagraph({required this.text, this.entryIds = const []});

  final String text;
  final List<String> entryIds;

  Map<String, Object?> toJson() => {'text': text, 'entry_ids': entryIds};

  static ReviewParagraph? fromJson(Object? json) {
    if (json is! Map) return null;
    final text = json['text'];
    if (text is! String) return null;
    final ids = json['entry_ids'];
    return ReviewParagraph(
      text: text,
      entryIds: ids is List
          ? [
              for (final id in ids)
                if (id is String) id,
            ]
          : const [],
    );
  }
}

/// 저장된 돌아보기 글. 그래프 숫자는 저장하지 않는다 — 열 때마다 기록에서 다시 센다.
final class PeriodReview {
  const PeriodReview({
    required this.period,
    required this.headline,
    required this.paragraphs,
    required this.model,
    required this.createdAt,
    this.question,
  });

  final ReviewPeriod period;
  final String headline;
  final List<ReviewParagraph> paragraphs;

  /// 다음 기간에 이어 볼 것 한 줄. 없을 수 있다.
  final String? question;
  final String model;
  final DateTime createdAt;

  String get key => period.key;

  /// 근거 일기 id 전부(겹침 없이, 나온 순서).
  List<String> get entryIds =>
      {for (final p in paragraphs) ...p.entryIds}.toList();

  /// 일기로 남길 때의 글.
  String get plainText => [
    headline,
    for (final p in paragraphs) p.text,
    ?question,
  ].join('\n\n');

  Map<String, Object?> toJson() => {
    'key': key,
    'headline': headline,
    'paragraphs': [for (final p in paragraphs) p.toJson()],
    if (question != null) 'question': question,
    'model': model,
    'created_at': createdAt.toIso8601String(),
  };

  static PeriodReview? fromJson(Object? json) {
    if (json is! Map) return null;
    final key = json['key'];
    final headline = json['headline'];
    final model = json['model'];
    final created = json['created_at'];
    final paragraphs = json['paragraphs'];
    if (key is! String ||
        headline is! String ||
        model is! String ||
        created is! String ||
        paragraphs is! List) {
      return null;
    }
    final period = ReviewPeriod.fromKey(key);
    final createdAt = DateTime.tryParse(created);
    if (period == null || createdAt == null) return null;
    final question = json['question'];
    return PeriodReview(
      period: period,
      headline: headline,
      paragraphs: [for (final p in paragraphs) ?ReviewParagraph.fromJson(p)],
      question: question is String ? question : null,
      model: model,
      createdAt: createdAt,
    );
  }
}
