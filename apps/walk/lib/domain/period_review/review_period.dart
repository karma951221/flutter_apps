/// 돌아보기 단위.
enum ReviewKind { week, month }

/// 돌아볼 기간 — 주(월요일 시작) 또는 달. [start] · [end] 는 로컬 날짜 0시(양 끝 포함).
final class ReviewPeriod {
  const ReviewPeriod._(this.kind, this.start, this.end);

  /// [day] 가 든 주(월 ~ 일).
  factory ReviewPeriod.weekOf(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final monday = DateTime(d.year, d.month, d.day - (d.weekday - 1));
    return ReviewPeriod._(
      ReviewKind.week,
      monday,
      DateTime(monday.year, monday.month, monday.day + 6),
    );
  }

  /// [day] 가 든 달.
  factory ReviewPeriod.monthOf(DateTime day) => ReviewPeriod._(
    ReviewKind.month,
    DateTime(day.year, day.month),
    DateTime(day.year, day.month + 1, 0),
  );

  factory ReviewPeriod.of(ReviewKind kind, DateTime day) => switch (kind) {
    ReviewKind.week => ReviewPeriod.weekOf(day),
    ReviewKind.month => ReviewPeriod.monthOf(day),
  };

  /// 저장 키에서 되살린다. 읽을 수 없으면 null.
  static ReviewPeriod? fromKey(String key) {
    final parts = key.split(':');
    if (parts.length != 2) return null;
    final kind = ReviewKind.values.where((k) => k.name == parts[0]).firstOrNull;
    final day = DateTime.tryParse(parts[1]);
    if (kind == null || day == null) return null;
    return ReviewPeriod.of(kind, day);
  }

  final ReviewKind kind;
  final DateTime start;
  final DateTime end;

  /// `week:2026-12-07` · `month:2026-11-01`.
  String get key =>
      '${kind.name}:${start.year.toString().padLeft(4, '0')}-'
      '${start.month.toString().padLeft(2, '0')}-'
      '${start.day.toString().padLeft(2, '0')}';

  int get days =>
      DateTime.utc(
        end.year,
        end.month,
        end.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
      1;

  ReviewPeriod get previous =>
      ReviewPeriod.of(kind, DateTime(start.year, start.month, start.day - 1));

  /// [now] 기준으로 이미 끝난 기간인가(끝날 다음 0시가 지났다).
  bool isEndedAt(DateTime now) =>
      !now.isBefore(DateTime(end.year, end.month, end.day + 1));

  /// [now] 에 끝나 있는 가장 최근 기간부터 [count] 개, 최신순.
  static List<ReviewPeriod> recentEnded(
    ReviewKind kind,
    DateTime now, {
    int count = 1,
  }) {
    var p = ReviewPeriod.of(kind, now).previous;
    final out = <ReviewPeriod>[];
    for (var i = 0; i < count; i++) {
      out.add(p);
      p = p.previous;
    }
    return out;
  }

  @override
  bool operator ==(Object other) => other is ReviewPeriod && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'ReviewPeriod($key)';
}
