import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../entity/location_point.dart';
import '../entity/stay.dart';
import '../recorder/location_recorder.dart';
import '../recorder/recorder_status.dart';
import '../repository/location_repository.dart';
import 'location_sync.dart';
import 'open_end.dart';
import 'track_analyzer.dart';

/// 고른 날들의 위치 기록만 지운다. 일기 글 · 사진 위치와 장소 이름 캐시는 그대로다.
///
/// 되살아나지 않게 하는 것 — inbox 를 먼저 수거하고, 지운 기간을 저장소에 남겨 늦게 온 그 기간의 점을
/// 받지 않고([LocationRepository.insertAll]), 앞뒤 점을 지운 기간 너머로 잇지 않는다
/// ([LocationPoint.erasedAfter]). 경계를 걸친 머문 곳은 앞날 끝 · 뒷날 시작까지만 남게 경계 점을 넣는다.
@injectable
class LocationEraser {
  LocationEraser(this._sync, this._repository, this._recorder, this._clock);

  final LocationSync _sync;
  final LocationRepository _repository;
  final LocationRecorder _recorder;
  final Clock _clock;

  /// 경계를 걸친 머문 곳을 찾으려고 지울 기간 앞뒤로 더 읽는 길이.
  static const _lookAround = Duration(days: 1);

  /// [first] ~ [last] 날(현지, 양 끝 포함)을 지운다. 오늘이 들면 지금까지만 — 뒤에 기록되는 점은 쌓인다.
  /// 지운 것(점 · 그날에 걸쳐 있던 머문 곳)이 있으면 true. 수거 · 네이티브 호출이 실패하면 아무것도 지우지 않고 던진다.
  Future<bool> eraseDays(DateTime first, DateTime last) async {
    final from = DateTime(first.year, first.month, first.day);
    final to = DateTime(last.year, last.month, last.day + 1);
    await _sync.run();
    final now = _clock.now();
    final past = !to.isAfter(now);
    final until = past ? to : now;
    if (!from.isBefore(until)) return false;
    final boundary = await _boundary(from, until, now, keepAfter: past);
    await _recorder.forgetLastSaved(from, until);
    final deleted = await _repository.deleteBetween(
      from,
      until,
      boundary: boundary,
    );
    return deleted > 0 || boundary.isNotEmpty;
  }

  Future<List<LocationPoint>> _boundary(
    DateTime from,
    DateTime until,
    DateTime now, {
    required bool keepAfter,
  }) async {
    final points = await _repository.pointsAround(
      from.subtract(_lookAround),
      until.add(_lookAround),
    );
    if (points.isEmpty) return const [];
    final stays = TrackAnalyzer()
        .analyze(points, openEnd: stayOpenEnd(points, await _status(), now))
        .stays;
    LocationPoint? lastBefore(DateTime at) =>
        points.where((p) => p.recordedAt.isBefore(at)).lastOrNull;
    bool crosses(DateTime at) =>
        stays.any((Stay s) => s.start.isBefore(at) && !s.end.isBefore(at));

    final before = crosses(from) ? lastBefore(from) : null;
    final after = keepAfter && crosses(until) ? lastBefore(until) : null;
    return [
      // 앞날의 머문 곳은 자정 직전까지. 정지 감지 점이 아니라 여기서 닫힌다.
      if (before != null)
        before.copyWith(
          recordedAt: from.subtract(const Duration(milliseconds: 1)),
          stillStart: false,
          erasedAfter: false,
        ),
      // 뒷날의 머문 곳은 자정부터.
      if (after != null) after.copyWith(recordedAt: until, erasedAfter: false),
    ];
  }

  Future<RecorderStatus> _status() async {
    try {
      return await _recorder.status();
    } catch (_) {
      return const RecorderStatus.off();
    }
  }
}
