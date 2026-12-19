import 'package:freezed_annotation/freezed_annotation.dart';

part 'answer_feedback.freezed.dart';

/// 답 말풍선의 좋아요 · 싫어요.
enum AnswerRating { up, down }

/// 싫어요 이유 칩. 이름은 저장 · 학습 요청에 그대로 쓴다 — 바꾸지 않는다.
enum AnswerDislikeReason {
  tooLong,
  tooShort,
  wrong,
  notMyTaste,
  generic,
  tone,
  misreadRecords;

  /// 학습 요청에 쓰는 한국어 이름.
  String get promptLabel => switch (this) {
    tooLong => '너무 길어',
    tooShort => '너무 짧아',
    wrong => '틀렸어',
    notMyTaste => '내 취향 아니야',
    generic => '뻔해',
    tone => '말투가 별로',
    misreadRecords => '기록을 잘못 봤어',
  };

  /// 저장된 이름 → 값. 모르는 이름은 버린다.
  static List<AnswerDislikeReason> parseAll(Iterable<String> names) => [
    for (final n in names)
      for (final r in values)
        if (r.name == n) r,
  ];
}

/// 한 줄 글의 최대 글자(코드 포인트) 수.
const maxFeedbackNoteChars = 200;

/// 저장된 턴 하나의 평가. [reasons] · [note] 는 싫어요일 때만 남긴다.
///
/// `toString` 은 한 줄 글을 담지 않는다.
@freezed
class AnswerFeedback with _$AnswerFeedback {
  @override
  final AnswerRating rating;
  @override
  final List<AnswerDislikeReason> reasons;
  @override
  final String? note;
  @override
  final DateTime ratedAt;

  const AnswerFeedback({
    required this.rating,
    this.reasons = const [],
    this.note,
    required this.ratedAt,
  });

  @override
  String toString() =>
      'AnswerFeedback(${rating.name}, reasons: ${reasons.length}, '
      'note: ${note != null})';
}

/// 한 줄 글 정리 — 줄바꿈 · 연속 빈칸을 빈칸 하나로, 앞뒤 trim, 글자 수 상한. 비면 null.
String? normalizeFeedbackNote(String? raw) {
  if (raw == null) return null;
  final line = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (line.isEmpty) return null;
  final runes = line.runes;
  if (runes.length <= maxFeedbackNoteChars) return line;
  return String.fromCharCodes(runes.take(maxFeedbackNoteChars)).trim();
}
