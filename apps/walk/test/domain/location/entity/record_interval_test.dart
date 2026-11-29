import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/location/entity/record_interval.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';

void main() {
  test('평소는 normal 모드, 고정 주기는 dense 모드', () {
    expect(const RecordInterval.normal().mode, RecordMode.normal);
    expect(const RecordInterval.normal().fixedSeconds, isNull);
    for (final i in RecordInterval.presets) {
      expect(i.mode, RecordMode.dense);
      expect(i.fixedSeconds, greaterThanOrEqualTo(RecordInterval.minSeconds));
    }
    expect(const RecordInterval.fixed(45).fixedSeconds, 45);
  });

  test('자주 쓰는 고정 주기 — 5초 · 10초 · 30초 · 1분', () {
    expect(RecordInterval.presets.map((i) => i.fixedSeconds), [5, 10, 30, 60]);
  });

  test('범위는 네이티브와 같은 5~600초', () {
    expect(RecordInterval.minSeconds, 5);
    expect(RecordInterval.maxSeconds, 600);
    expect(RecordInterval.isValidSeconds(4), isFalse);
    expect(RecordInterval.isValidSeconds(5), isTrue);
    expect(RecordInterval.isValidSeconds(600), isTrue);
    expect(RecordInterval.isValidSeconds(601), isFalse);
  });

  test('30초 이하 고정 주기만 자세히', () {
    expect(const RecordInterval.normal().isDetailed, isFalse);
    expect(const RecordInterval.fixed(30).isDetailed, isTrue);
    expect(const RecordInterval.fixed(31).isDetailed, isFalse);
  });

  test('예전 설정 이전: normal → 평소, dense(주기 없음 = 5초) → 5초', () {
    expect(
      recordIntervalOf(
        const RecorderStatus.running(RecordMode.normal, stillDetection: true),
      ),
      const RecordInterval.normal(),
    );
    expect(
      recordIntervalOf(
        const RecorderStatus.running(RecordMode.dense, stillDetection: false),
      ),
      const RecordInterval.fixed(5),
    );
    expect(
      recordIntervalOf(const RecorderStatus.blocked(RecordMode.dense)),
      const RecordInterval.fixed(5),
    );
    expect(recordIntervalOf(const RecorderStatus.off()), isNull);
  });

  test('상태의 초를 프리셋에 맞추지 않고 그대로 쓴다(범위 밖은 끝값)', () {
    expect(
      RecordInterval.of(RecordMode.dense, 10),
      const RecordInterval.fixed(10),
    );
    expect(
      RecordInterval.of(RecordMode.dense, 20),
      const RecordInterval.fixed(20),
    );
    expect(
      RecordInterval.of(RecordMode.dense, 45),
      const RecordInterval.fixed(45),
    );
    expect(
      RecordInterval.of(RecordMode.dense, 150),
      const RecordInterval.fixed(150),
    );
    expect(
      RecordInterval.of(RecordMode.dense, 600),
      const RecordInterval.fixed(600),
    );
    expect(
      RecordInterval.of(RecordMode.dense, 1),
      const RecordInterval.fixed(5),
    );
    expect(
      RecordInterval.of(RecordMode.dense, 9999),
      const RecordInterval.fixed(600),
    );
    // 평소 모드면 저장된 주기와 상관없이 평소.
    expect(
      RecordInterval.of(RecordMode.normal, 30),
      const RecordInterval.normal(),
    );
  });
}
