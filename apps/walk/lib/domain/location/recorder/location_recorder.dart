import '../entity/location_point.dart';
import '../entity/record_interval.dart';
import '../entity/record_mode.dart';
import 'recorder_status.dart';

/// 네이티브 위치 기록 서비스. 점은 네이티브 inbox 에 쌓이고 [drain] 으로 가져와
/// 저장한 뒤 [ack] 로 비운다.
abstract interface class LocationRecorder {
  Future<RecorderStatus> status();
  Future<void> start(RecordMode mode);
  Future<void> stop();

  /// 기록 주기를 바꾼다(평소 ↔ 고정 주기 · 주기 초). 떠 있는 서비스는 곧바로 새 요청을 건다.
  Future<void> setInterval(RecordInterval interval);

  /// 시스템 배터리 최적화 화면을 연다. 앱은 아무것도 바꾸지 않는다.
  Future<void> openBatterySettings();

  /// inbox 의 오래된 점부터 최대 [limit] 개. 비우지는 않는다.
  Future<List<({int id, LocationPoint point})>> drain({int limit = 2000});

  /// [upToId] 이하 점을 inbox 에서 지운다.
  Future<void> ack(int upToId);

  /// inbox 를 모두 비운다(아직 수거하지 않은 점까지). 기록 모두 지우기가 저장소보다 먼저 부른다 —
  /// 남겨 두면 다음 수거가 지운 기록을 다시 들여온다.
  Future<void> clearInbox();

  /// 네이티브가 들고 있는 마지막 점이 `[from, until)` 이면 잊는다. 그 기간의 기록을 지운 뒤 기록을 끌 때
  /// 남기는 끝 표시가 지운 자리를 되살리지 않게 한다.
  Future<void> forgetLastSaved(DateTime from, DateTime until);
}
