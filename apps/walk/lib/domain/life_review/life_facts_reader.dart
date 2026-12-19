import 'dart:convert';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../alarm/ring_log.dart';
import '../alarm/ring_log/ring_archive.dart';
import '../alarm/usecase/ring_archiver.dart';
import '../chat/tool/location_tools.dart';
import '../chat/tool/tool_input.dart';
import '../diary/entity/diary_entry.dart';
import '../diary/repository/diary_repository.dart';
import '../settings/repository/settings_repository.dart';
import '../walk/entity/daily_activity.dart';
import '../walk/entity/health_access.dart';
import '../walk/repository/activity_repository.dart';
import 'life_facts.dart';

/// 기간의 기록을 기기 안에서 모아 [LifeFacts] 로 낸다. **던지지 않는다** — 원천마다 따로 삼킨다.
///
/// 머문 곳은 물어보기의 `visited_places` 도구([LocationTools])를 그대로 부른다 — 지도 화면과 같은
/// 계산 · 이름 캐시 · 조회 예산을 공유하고, 결과에 좌표가 없다는 약속도 함께 따라온다.
@lazySingleton
class LifeFactsReader {
  LifeFactsReader(
    this._location,
    this._activity,
    this._archiver,
    this._rings,
    this._diary,
    this._settings,
  );

  final LocationTools _location;
  final ActivityRepository _activity;
  final RingArchiver _archiver;
  final RingArchive _rings;
  final DiaryRepository _diary;
  final SettingsRepository _settings;

  /// 한 번에 읽는 일기 수 상한. 한 달에 이보다 많으면 앞쪽(오래된 것)부터 든다.
  static const maxEntries = 400;

  /// [from] ~ [to] 의 로컬 날짜(시각은 무시, 양 끝 포함).
  Future<LifeFacts> read(DateTime from, DateTime to) async {
    final start = DateTime(from.year, from.month, from.day);
    final last = DateTime(to.year, to.month, to.day);
    final end = DateTime(last.year, last.month, last.day, 23, 59, 59, 999);

    final stays = await _stays(start, last);
    final steps = await _steps(start, last);
    final wakes = await _wakes(start, last);
    final entries = await _entries(start, end);
    var goal = 0;
    try {
      goal = _settings.load().stepGoal;
    } catch (_) {}
    return LifeFacts(
      from: start,
      to: last,
      stays: stays ?? const [],
      steps: steps ?? const [],
      wakes: wakes,
      entries: entries,
      stepGoal: goal,
      locationOn: stays != null,
      stepsOn: steps != null,
    );
  }

  /// 위치 기록이 없거나 읽지 못하면 null.
  Future<List<StayFact>?> _stays(DateTime from, DateTime to) async {
    try {
      final result = await _location.run(LocationTools.visitedName, {
        'from': toolDay(from),
        'to': toolDay(to),
      });
      return parseVisitedStays(result.json);
    } catch (_) {
      return null;
    }
  }

  Future<List<DailyActivity>?> _steps(DateTime from, DateTime to) async {
    try {
      if (await _activity.access() != HealthAccess.granted) return null;
      final result = await _activity.dailyActivities(from, to);
      return switch (result) {
        Ok(:final value) => [
          ...value,
        ]..sort((a, b) => a.date.compareTo(b.date)),
        Err() => null,
      };
    } catch (_) {
      return null;
    }
  }

  Future<List<WakeFact>> _wakes(DateTime from, DateTime to) async {
    try {
      await _archiver.archive();
    } catch (_) {
      // 옮겨 담기 실패는 이미 쌓인 기록을 읽는 데 지장이 없다.
    }
    try {
      final read = await _rings.read(
        from: from,
        to: DateTime(to.year, to.month, to.day + 1),
      );
      final groups = ringLogGroups(read, []);
      return [
        for (final g in groups.reversed)
          WakeFact(
            at: g.at,
            rangAt: g.rangAt,
            endedAt: g.endedAt,
            snoozes: g.snoozes,
            skipped: g.skipped,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<List<DiaryEntry>> _entries(DateTime from, DateTime to) async {
    try {
      return await _diary.searchEntries(from: from, to: to, limit: maxEntries);
    } catch (_) {
      return const [];
    }
  }
}

/// `visited_places` 결과 JSON → 머문 곳. 오류 결과(`error` 키)면 null(위치 기록 없음).
List<StayFact>? parseVisitedStays(String json) {
  final decoded = jsonDecode(json);
  if (decoded is! Map<String, Object?>) return null;
  if (decoded.containsKey('error')) return null;
  final stays = decoded['stays'];
  if (stays is! List) return null;
  final out = <StayFact>[];
  for (final s in stays) {
    if (s is! Map) continue;
    final date = s['date'];
    final start = s['start'];
    final end = s['end'];
    if (date is! String || start is! String || end is! String) continue;
    final from = _at(date, start);
    final until = _at((s['end_date'] as String?) ?? date, end);
    if (from == null || until == null) continue;
    final place = s['place'];
    out.add(
      StayFact(
        start: from,
        end: until,
        place: place is String && place.trim().isNotEmpty ? place.trim() : null,
      ),
    );
  }
  return out..sort((a, b) => a.start.compareTo(b.start));
}

DateTime? _at(String day, String time) {
  final d = day.split('-');
  final t = time.split(':');
  if (d.length != 3 || t.length < 2) return null;
  final parts = [...d, ...t.take(2)].map(int.tryParse).toList();
  if (parts.any((p) => p == null)) return null;
  return DateTime(parts[0]!, parts[1]!, parts[2]!, parts[3]!, parts[4]!);
}
