import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;
import 'package:drift_flutter/drift_flutter.dart';

/// 다른 연결이 잠근 동안 기다리는 한도.
const scheduleBusyTimeout = Duration(seconds: 2);

/// WAL 로 바꾸기를 다시 해 보는 횟수와 사이.
const _walAttempts = 10;
const _walRetry = Duration(milliseconds: 20);

/// 일정 DB 파일을 연다. 헤드리스 엔진(하루 작업 · 시간대)이 읽는 동안 메인 엔진도 같은 파일을 연다.
QueryExecutor openScheduleDatabase() =>
    driftDatabase(name: 'schedule', native: scheduleDatabaseOptions);

/// 연결마다 — 쓰는 쪽이 있어도 읽히게 WAL 로, 잠겼으면 잠깐 기다린다.
///
/// `setup` 은 drift 의 DB isolate 로 넘어가므로 아무것도 붙잡지 않는다.
final scheduleDatabaseOptions = DriftNativeOptions(
  setup: (db) {
    db.execute('PRAGMA busy_timeout = ${scheduleBusyTimeout.inMilliseconds}');
    // 처음 바꿀 때 다른 연결이 쓰고 있으면 busy_timeout 을 기다리지 않고 막힌다. 끝내 못 바꿔도 연다 —
    // 다음에 여는 쪽이 바꾼다.
    for (var i = 0; i < _walAttempts; i++) {
      try {
        db.execute('PRAGMA journal_mode = WAL');
        return;
      } on SqliteException {
        sleep(_walRetry);
      }
    }
  },
);
