import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 잠금을 풀지 않고 알람을 끄는 전용 울림 화면(QA 2026-12-24). 하나라도 빠지면 전체 화면 알림이
/// 조용히 MainActivity 로 돌아가 잠금을 풀어야 끌 수 있다.
const _service =
    'third_party/alarm/android/src/main/kotlin/com/gdelataillade/alarm/alarm/AlarmService.kt';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
  final action = RegExp(
    r'const val ACTION_RING = "([^"]+)"',
  ).firstMatch(File(_service).readAsStringSync())!.group(1)!;
  final handlers = RegExp(r'<activity\b.*?</activity>', dotAll: true)
      .allMatches(manifest)
      .map((match) => match.group(0)!)
      .where((block) => block.contains('android:name="$action"'))
      .toList();

  test('포크의 울림 인텐트는 AlarmRingActivity 하나만 받는다', () {
    expect(handlers, hasLength(1));
    expect(handlers.single, contains('android:name=".AlarmRingActivity"'));
  });

  test('잠금 화면 위로 뜨고 화면을 켠다', () {
    expect(handlers.single, contains('android:showWhenLocked="true"'));
    expect(handlers.single, contains('android:turnScreenOn="true"'));
  });

  test('앱과 다른 태스크이고 밖에서 열 수 없다', () {
    expect(handlers.single, contains('android:launchMode="singleInstance"'));
    expect(handlers.single, contains(RegExp(r'android:taskAffinity="[^"]+"')));
    expect(handlers.single, contains('android:exported="false"'));
  });

  test('앱 전체(MainActivity)는 잠금 위에 드러내지 않는다', () {
    expect('android:showWhenLocked'.allMatches(manifest), hasLength(1));
  });
}
