import 'dart:async';
import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/period_review/period_review.dart';
import '../../domain/period_review/review_period.dart';
import '../../domain/period_review/review_store.dart';

/// 돌아보기 글을 SharedPreferences 의 JSON 한 칸에 둔다. 한 해에 주 52 · 달 12 편, 편마다 몇 KB 라 충분하다.
/// 일기 DB 와 따로 둔 것은 일기 스키마 버전을 올리지 않기 위해서다(다른 작업과 겹침 방지).
@LazySingleton(as: ReviewStore)
class PrefsReviewStore implements ReviewStore {
  PrefsReviewStore(this._prefs);

  final SharedPreferences _prefs;
  final _changes = StreamController<void>.broadcast();

  static const itemsKey = 'walk.review.items';
  static const seenKey = 'walk.review.seen';
  static const lastAutoKey = 'walk.review.lastAuto';
  static String autoKey(ReviewKind kind) => 'walk.review.auto.${kind.name}';

  /// 열어 본 키를 이만큼만 기억한다.
  static const maxSeen = 40;

  @override
  List<PeriodReview> all() {
    final raw = _prefs.getString(itemsKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [for (final j in list) ?PeriodReview.fromJson(j)]
        ..sort((a, b) => b.period.start.compareTo(a.period.start));
    } catch (_) {
      return const [];
    }
  }

  @override
  PeriodReview? find(ReviewPeriod period) =>
      all().where((r) => r.period == period).firstOrNull;

  Future<void> _write(List<PeriodReview> items) async {
    await _prefs.setString(
      itemsKey,
      jsonEncode([for (final r in items) r.toJson()]),
    );
    _changes.add(null);
  }

  @override
  Future<void> save(PeriodReview review) =>
      _write([...all().where((r) => r.period != review.period), review]);

  @override
  Future<void> delete(ReviewPeriod period) =>
      _write(all().where((r) => r.period != period).toList());

  @override
  Stream<void> get changes => _changes.stream;

  @override
  bool autoOn(ReviewKind kind) => _prefs.getBool(autoKey(kind)) ?? false;

  @override
  Future<void> setAutoOn(ReviewKind kind, bool on) async {
    await _prefs.setBool(autoKey(kind), on);
    _changes.add(null);
  }

  List<String> get _seen => _prefs.getStringList(seenKey) ?? const [];

  @override
  bool seen(ReviewPeriod period) => _seen.contains(period.key);

  @override
  Future<void> markSeen(ReviewPeriod period) async {
    if (seen(period)) return;
    final next = [..._seen, period.key];
    await _prefs.setStringList(
      seenKey,
      next.length > maxSeen ? next.sublist(next.length - maxSeen) : next,
    );
    _changes.add(null);
  }

  @override
  DateTime? get lastAutoAttempt {
    final raw = _prefs.getString(lastAutoKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> setLastAutoAttempt(DateTime day) =>
      _prefs.setString(lastAutoKey, day.toIso8601String());
}
