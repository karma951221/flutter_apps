import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../../domain/location/entity/location_point.dart';
import '../../domain/location/entity/record_interval.dart';
import '../../domain/location/entity/record_mode.dart';
import '../../domain/location/recorder/location_recorder.dart';
import '../../domain/location/recorder/recorder_status.dart';

/// `LocationRecordChannel.kt`(`com.karma.walk/location_record`)로 위치 기록
/// 서비스를 다룬다.
///
/// 채널 약속:
/// - `start` ← `{mode: "normal"|"dense"}`, `stop` → null
/// - `setMode` ← `{mode, intervalSec?: int}` — 고정 주기(`dense`)면 주기(초, 5~600)를 함께 보낸다
/// - `status` → `{state: "off"|"running"|"blocked", mode, intervalSec: int, stillDetection: bool,
///   recordingSince: epoch millis UTC?}` (지금 서비스 인스턴스가 기록을 시작한 시각, 되살렸으면 null)
/// - `drain` ← `{limit}` → `[{id, t: epoch millis UTC, lat, lng, acc: double?, mode, still}]` (id 오름차순)
/// - `ack` ← `{upToId}`
/// - `clearInbox` → null (inbox 의 점을 모두 지운다)
/// - `forgetLastSaved` ← `{from, until}` epoch millis UTC (마지막 점이 그 사이면 잊는다)
/// - `openBatterySettings` → null (시스템 배터리 최적화 화면)
@LazySingleton(as: LocationRecorder)
class ChannelLocationRecorder implements LocationRecorder {
  const ChannelLocationRecorder();

  static const channelName = 'com.karma.walk/location_record';
  static const _channel = MethodChannel(channelName);

  @override
  Future<RecorderStatus> status() async {
    final map = await _channel.invokeMapMethod<String, Object?>('status');
    final mode = _mode(map?['mode']);
    // 이 값이 없던 예전 네이티브는 5초 고정이었다.
    final intervalSec = switch (map?['intervalSec']) {
      final num n => n.toInt(),
      _ => RecordInterval.minSeconds,
    };
    return switch (map?['state']) {
      'running' => RecorderStatus.running(
        mode,
        stillDetection: map?['stillDetection'] == true,
        recordingSince: switch (map?['recordingSince']) {
          final num ms => DateTime.fromMillisecondsSinceEpoch(
            ms.toInt(),
            isUtc: true,
          ),
          _ => null,
        },
        intervalSec: intervalSec,
      ),
      'blocked' => RecorderStatus.blocked(mode, intervalSec: intervalSec),
      _ => const RecorderStatus.off(),
    };
  }

  @override
  Future<void> start(RecordMode mode) =>
      _channel.invokeMethod<void>('start', {'mode': mode.name});

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stop');

  @override
  Future<void> setInterval(RecordInterval interval) =>
      _channel.invokeMethod<void>('setMode', {
        'mode': interval.mode.name,
        'intervalSec': ?interval.fixedSeconds,
      });

  @override
  Future<void> openBatterySettings() =>
      _channel.invokeMethod<void>('openBatterySettings');

  @override
  Future<List<({int id, LocationPoint point})>> drain({
    int limit = 2000,
  }) async {
    final rows = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'drain',
      {'limit': limit},
    );
    return [
      for (final row in rows ?? const <Map<Object?, Object?>>[])
        (
          id: (row['id']! as num).toInt(),
          point: LocationPoint(
            recordedAt: DateTime.fromMillisecondsSinceEpoch(
              (row['t']! as num).toInt(),
              isUtc: true,
            ),
            lat: (row['lat']! as num).toDouble(),
            lng: (row['lng']! as num).toDouble(),
            accuracyM: (row['acc'] as num?)?.toDouble(),
            mode: _mode(row['mode']),
            stillStart: row['still'] == true,
          ),
        ),
    ];
  }

  @override
  Future<void> ack(int upToId) =>
      _channel.invokeMethod<void>('ack', {'upToId': upToId});

  @override
  Future<void> clearInbox() => _channel.invokeMethod<void>('clearInbox');

  @override
  Future<void> forgetLastSaved(DateTime from, DateTime until) =>
      _channel.invokeMethod<void>('forgetLastSaved', {
        'from': from.millisecondsSinceEpoch,
        'until': until.millisecondsSinceEpoch,
      });

  static RecordMode _mode(Object? name) =>
      name == 'dense' ? RecordMode.dense : RecordMode.normal;
}
