# alarm 포크

walk 앱이 쓰는 [alarm](https://pub.dev/packages/alarm) 패키지의 포크다. 원본 저장소는
<https://github.com/gdelataillade/alarm>, 라이선스는 원본 그대로 MIT([LICENSE](LICENSE))다.

| 항목 | 값 |
|---|---|
| 기준 버전 | alarm **5.14.0** (pub.dev, sha256 `bdaafb634a957ae76a0320bdcb8909be3458383c60e2ab70a7f7c90ce8ac9a98`) |
| 복사 날짜 | 2026-10-05 |
| 복사 방법 | `~/.pub-cache/hosted/pub.dev/alarm-5.14.0` 을 그대로 복사하고 `example/` 만 지웠다 |
| 연결 | `apps/walk/pubspec.yaml` 의 `alarm: path: third_party/alarm`. 패키지 이름은 그대로 `alarm` 이라 import 는 바뀌지 않는다 |
| workspace | 루트 workspace 멤버가 **아니다**(`resolution: workspace` 없음). 포크 디렉터리에서 `flutter pub get` 하면 자기 `pubspec.lock` · `.dart_tool/` 을 만들고, 둘 다 커밋하지 않는다([.gitignore](.gitignore)) |
| 앱 analyze | `apps/walk/analysis_options.yaml` 이 `third_party/**` 를 제외한다. 포크는 원본의 `very_good_analysis` 규칙을 따른다 |

포크한 이유: 울리는 순간의 판단(소리 대체 · 무음 모드 진동 · 자동 멈춤 · 스누즈 횟수)은 패키지 네이티브
`AlarmService` 안에서만 할 수 있다. 근거는
[알람음 선택 스펙 §10](../../../../docs/superpowers/specs/2026-10-05-walk-alarm-sound-design.md).
위 연결 규칙(path 의존성 · 이 파일과 LICENSE 존재 · workspace 밖)은
`apps/walk/test/convention/package_boundary_test.dart` 가 지킨다.

## 재생성

pigeon 정의(`pigeons/alarm_api.dart`)나 `lib/model/*.dart` 의 json 모델을 바꾸면 포크 디렉터리에서 다시 만든다.

```bash
cd apps/walk/third_party/alarm
flutter pub get
dart run pigeon --input pigeons/alarm_api.dart
dart format lib/src/generated/platform_bindings.g.dart
dart run build_runner build --delete-conflicting-outputs
```

- pigeon 은 세 파일을 만든다 — `lib/src/generated/platform_bindings.g.dart`,
  `android/src/main/kotlin/com/gdelataillade/alarm/generated/FlutterBindings.g.kt`,
  `ios/alarm/Sources/alarm/generated/FlutterBindings.g.swift`.
- pigeon 의 Dart 출력은 포맷되지 않은 채 나온다. 원본 생성물은 `dart format` 을 거친 것이므로 **포맷까지 해야**
  원본과 같아진다. 포크의 SDK 하한이 `>=3.0.0` 이라 `dart format` 은 language 3.0 의 옛 줄바꿈 스타일로 맞춘다.
  `dart format .` 로 포크 전체를 돌려도 원본 파일은 바뀌지 않는다.
- build_runner 는 `json_serializable` 로 `lib/model/*.g.dart` 를 만든다(`build.yaml`). `json_serializable` 이
  `<6.10.0` 으로 묶인 이유는 `pubspec.yaml` 주석에 있다.
- 2026-10-05 확인: Flutter 3.41.7 · Dart 3.11.5, pigeon 25.5.0 · json_serializable 6.9.5 · build_runner 2.5.4 로
  위 절차를 돌리면 생성물이 원본과 **diff 0** 이다(`.dart_tool/build` 를 지운 뒤 build_runner 가 실제로 3개를 다시 씀).
  `pubspec.lock` 을 커밋하지 않으므로, 나중에 더 새 버전이 잡혀 바꾸지 않은 부분까지 생성물이 달라지면 그 도구를
  위 버전으로 `dev_dependencies` 에 고정한다.
- 필드를 더한 뒤에는 `git diff` 로 생성물 변경이 그 필드에 관한 줄뿐인지 본다.
- Dart 모델에 필드를 더하면 Kotlin `models/AlarmSettings.kt`(`fromWire` · 직렬화) 와 Swift 모델도 같이 맞춘다.
  필드는 pigeon 클래스 **끝에** 기본값과 함께 더한다(레거시 json · 이미 저장된 알람이 그대로 읽히도록).

## 테스트

```bash
# 포크 Kotlin 단위 테스트(JUnit, JVM). 먼저 apps/walk 에서 flutter pub get 이 돼 있어야
# 앱 Gradle 이 포크를 :alarm 프로젝트로 포함한다(.flutter-plugins-dependencies).
cd apps/walk/android
JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home" ./gradlew :alarm:testDebugUnitTest
# 이미 돈 결과라 UP-TO-DATE 로 끝나면 --rerun 을 붙인다
```

- 5.14.0 그대로에서 `testDebugUnitTest: 59 tests, 0 failed, 0 skipped`. 테스트 소스가 잡히지 않아 0개가 돌면
  `android/build.gradle` 이 빌드를 실패시킨다.
- 바꾼 Kotlin 은 순수 규칙 함수로 빼서 `android/src/test/kotlin/...` 에 JUnit 테스트를 더한다. 나머지는 에뮬레이터 시나리오로 본다.
- 포크 자체의 `flutter test`(`test/`)는 돌리지 않는다. 바꾼 Dart 동작은 앱 테스트(`apps/walk/test`)에서 확인한다.
  포크 경로를 따라 `apps/walk/test/third_party/alarm/<lib 아래 경로>_test.dart` 에 둔다
  (예: `lib/model/alarm_settings.dart` ↔ `test/third_party/alarm/model/alarm_settings_test.dart`).
- 포크를 바꾼 뒤에는 `apps/walk` 에서 `flutter analyze` · `flutter test` · `flutter build apk --debug` 까지 돌린다.

## 원본 올리기

원본 새 버전을 들일 때는 그 버전을 같은 방법으로 복사하고(`example/` 제외, 이 파일 · `.gitignore` 유지)
아래 표의 변경을 다시 적용한 뒤 위 재생성 · 테스트를 돌린다.

## 바꾼 점

원본 5.14.0 과 달라진 것을 태스크마다 한 줄씩 적는다. 포크에서 바꾼 코드에는 `Fork:` 주석을 단다.

| 태스크 | 바꾼 파일 | 내용 | 이유 |
|---|---|---|---|
| W0-T2 소리 대체 | `pigeons/alarm_api.dart`(+ 생성물 3개) · `lib/model/alarm_settings.dart`(+ `.g.dart`) · `android/…/models/AlarmSettings.kt` · `android/…/services/AudioService.kt` · `android/…/alarm/AlarmService.kt` · 테스트 `android/src/test/…/services/AudioFallbackTest.kt` | `AlarmSettings.androidFallbackAudioPath`(String?, 기본 null, wire 끝에 추가 · 없는 옛 json 은 null). `AudioService.playAudio` 가 `audioCandidates(primary, fallback)` 순서(대체 경로가 null 이거나 1차와 같으면 하나)로 `prepare` · `start` 를 시도하고, 실패하면 다음 후보로 넘어간다. 모두 실패하면 원래처럼 로그만 남긴다 | 1차 소리(복사한 기기 알람음 · 시스템 기본음)가 울리는 순간 재생에 실패하면 무음이었다. [스펙 §10](../../../../docs/superpowers/specs/2026-10-05-walk-alarm-sound-design.md) |
| W1-T1 무음 모드 진동 | `pigeons/alarm_api.dart`(+ 생성물 3개) · `lib/model/alarm_settings.dart`(+ `.g.dart`) · `android/…/models/AlarmSettings.kt` · `android/…/alarm/AlarmService.kt` · `android/…/services/AudioService.kt` · `android/…/services/VibrationService.kt` · 테스트 `android/src/test/…/alarm/RingerMuteTest.kt` | `AlarmSettings.androidSilentWhenRingerMuted`(bool, 기본 false, wire 끝에 추가 · 없는 옛 json 은 false). `AlarmService.ringAlarm` 이 울리는 순간 `shouldMuteForRinger(optIn, AudioManager.ringerMode)`(켜져 있고 벨소리 모드가 NORMAL 이 아니면 참)로 판단해, 참이면 스트림 볼륨 설정 · 볼륨 강제 · 오디오 포커스를 건너뛰고 `AudioService.playAudio(muted = true)` 로 `MediaPlayer` 를 볼륨 0 으로 재생(페이드 없음)하며 `vibrate` 와 상관없이 진동한다. `VibrationService` 는 진동에 알람 용도를 붙인다(API 33+ `VibrationAttributes.USAGE_ALARM`, 26~32 `AudioAttributes.USAGE_ALARM`) | 무음 · 진동 모드에서 알람이 소리 없이 진동만 하도록. 재생을 멈추면 패키지가 "안 울림"으로 보고 알람을 지우므로 재생은 유지한다. [웨이브 1 스펙](../../../../docs/superpowers/specs/2026-10-05-walk-alarm-wave1-design.md) |
| W1 리뷰 트리거 API | `android/…/alarm/AlarmPlugin.kt` · `android/…/alarm/EngineRegistry.kt`(신규) · 테스트 `android/src/test/…/alarm/EngineRegistryTest.kt` | `AlarmPlugin.alarmTriggerApi` 를 엔진(`BinaryMessenger`)마다 따로 기억하는 `EngineRegistry` 로 바꿨다. 아직 붙어 있는 엔진 중 가장 나중에 붙은 엔진의 API 를 쓰고, `onDetachedFromEngine` 은 그 엔진의 것만 지운다(읽기 전용 프로퍼티) | 원본은 detach 때 무조건 null 로 비워서, 앱 엔진이 헤드리스 resync 엔진보다 나중에 붙은 뒤 헤드리스 엔진이 내려가면 앱 엔진이 울림 · 멈춤 · 스누즈 이벤트를 더 받지 못했다 |
| W2 리뷰 알림 아이콘 | `android/…/services/NotificationService.kt` · `android/…/services/NotificationOnKillService.kt` · 테스트 `android/src/test/…/services/NotificationIconTest.kt` | 알림 작은 아이콘을 `smallIconResId(requested, lookup)` 로 고른다. 이름이 있고 `getIdentifier` 로 찾으면 그 drawable, 이름이 없거나 못 찾으면 원본의 앱 아이콘 대신 플랫폼 단색 `android.R.drawable.ic_lock_idle_alarm`. 앱이 죽을 때 알림도 같은 대체 아이콘을 쓴다 | walk 의 런처 아이콘이 적응형(`mipmap-anydpi-v26` 만)이 되어, 아이콘 이름 없이 걸린 옛 회차가 상태바에 덩어리로 보이고 안드로이드 8.0 에서는 알림이 실패할 수 있었다 |
| W3-T1 스누즈 횟수 · 자동 멈춤 | `pigeons/alarm_api.dart`(+ 생성물 3개) · `lib/model/alarm_settings.dart`(+ `.g.dart`) · `lib/model/alarm_event.dart` · `lib/alarm.dart`(`_applyMove`) · `android/…/models/AlarmSettings.kt` · `android/…/services/SnoozeCoordinator.kt` · `android/…/alarm/AlarmService.kt` · 테스트 `android/src/test/…/models/SnoozeRuleTest.kt` · `android/src/test/…/alarm/AutoStopTest.kt` · 앱 `test/third_party/alarm/model/alarm_settings_test.dart` · `alarm_event_test.dart` | `AlarmSettings` 에 `snoozeCount`(int, 기본 0) · `androidSnoozeLimit`(int?, 기본 null = 무제한) · `androidAutoStopAfter`(Duration?, Kotlin `androidAutoStopAfterMillis`, 기본 null = 안 멈춤)을 wire 끝에 더했다(없는 옛 json 은 기본값). 규칙 `nextAfterSnooze(next)`(Dart · Kotlin 같은 이름): 시각을 옮기고 count+1, count+1 ≥ 한도면 `androidSnoozeDuration` · 스누즈 버튼을 지워 다음 울림의 알림 · 울림 화면 모두 스누즈가 없다. `SnoozeCoordinator` 가 이 규칙으로 다시 걸고, Dart `_applyMove` 는 `AlarmMoved.applyTo`(스누즈면 같은 규칙, 그 밖의 이동은 시각만)로 Dart 저장소를 맞춘다. `AlarmService.ringAlarm` 이 울림 시작 때 `autoStopDelayMillis(settings)`(null · 0 이하면 없음) 뒤 `handleStopAlarmCommand(id)` 를 메인 `Handler` 에 걸고, `stopAlarm`(끄기 · 스누즈 · 큐 제거) · `onDestroy` 와 같은 id 의 다시 울림에서 취소한다 | 앱이 꺼져 있어도 알림 스누즈가 정확히 세지고, Dart 저장소가 옛 count 로 `Alarm.init` 때 다시 걸지 않도록. 자동 멈춤은 울림 서비스와 같은 프로세스라 앱 프로세스 없이도 확실하다. [웨이브 3 스펙 §2 · §4](../../../../docs/superpowers/specs/2026-10-05-walk-alarm-wave3-design.md) |
| W3-T1 리뷰 스누즈 표식 횟수 | `pigeons/alarm_api.dart`(+ 생성물 3개) · `lib/model/alarm_event.dart` · `lib/model/alarm_settings.dart` · `lib/alarm.dart`(주석) · `android/…/models/HostAlarmEvent.kt` · `android/…/services/SnoozeCoordinator.kt` · 테스트 `android/src/test/…/models/HostAlarmEventTest.kt` · `SnoozeRuleTest.kt` · 앱 `test/third_party/alarm/model/alarm_event_test.dart` | 스누즈 표식(`HostAlarmEvent` · `AlarmEventWire`)에 스누즈 뒤 호스트의 `snoozeCount`(int?, 끝에 추가 · 기본 null · 옛 표식은 null)를 싣는다. `HostAlarmEvent.snoozed(deferred, recordedAtMillis)` 가 만든다. Dart `AlarmMoved.snoozeCount` 가 있으면 `applyTo` 가 `AlarmSettings.snoozedTo(next, snoozeCount:)` 로 그 총횟수를 그대로 쓰고(한도 판단은 `nextAfterSnooze` 와 같음), 없으면 예전처럼 하나 센다 | 표식은 알람마다 키 하나라 앱이 꺼진 채 여러 번 스누즈하면 마지막 표식만 남는다. 표식 수를 세면 Dart count 가 모자라 스누즈가 켜진 채 남고, 다음 `set()`(`Alarm.init` 의 checkAlarm · rearmAll)이 한도를 넘긴 스누즈를 되살렸다 |
| W4-T3 울림 기록 | `android/…/services/RingLog.kt`(신규) · `android/…/alarm/AlarmService.kt` · 테스트 `android/src/test/…/services/RingLogTest.kt` | `RingLog` 가 SharedPreferences `walk_ring_log`(`RingLog.PREFS_NAME`, 앱과 약속한 이름)에 한 줄에 JSON 하나 `{"at":millis,"packageId":id,"kind":…}` 를 오래된 것부터 최근 200개(`MAX_ENTRIES`) 둔다. 종류 `RingLogKind`: `rang` · `stopped` · `autoStopped` · `snoozed` · `skipped`(앱이 덧붙임). `AlarmService.ringAlarm` 이 포그라운드 시작 뒤 `rang`, `handleStopAlarmCommand(id, automatic)` 이 그 알람이 **울리는 중일 때만** `stopped`(자동 멈춤 `Handler` 는 `automatic = true` 로 `autoStopped`) — `RingLog.stopKind`, `silenceRing` 이 울리는 알람을 조용히 하면 `snoozed`(알림 스누즈 `SnoozeCoordinator` · Dart 스누즈의 `clearForReplace` 둘 다 여기를 지난다 — Dart 스누즈가 여기로 오는 것은 아래 'W4-T3 리뷰' 행의 `Alarm.set` 변경 뒤부터). 기록 실패는 로그만 남긴다. 앱은 `walk/ring_log` 채널(`RingLogChannel.kt`)로 `RingLog.read` · `append` 를 부른다 | 앱이 꺼진 채 울리고 알림으로 끈 회차도 기록에 남도록. Dart 만으로는 엔진이 없을 때를 놓친다. Dart 는 취소 · sync 로 울리지 않은 알람도 멈추므로 울리는 중일 때만 끔으로 센다. [웨이브 4 스펙 §2 · §4](../../../../docs/superpowers/specs/2026-10-07-walk-alarm-wave4-design.md) |
| W4-T3 리뷰 앱 스누즈 기록 | `lib/alarm.dart`(`set`) · `android/…/api/AlarmApiImpl.kt`(`clearsForReplace` · `setAlarm`) · `android/…/alarm/AlarmService.kt`(`silenceRing` KDoc) · 테스트 `android/src/test/…/api/AlarmApiImplTest.kt` · 앱 `test/third_party/alarm/alarm_set_test.dart` | Dart `Alarm.set` 이 같은 id 의 저장된 알람이 **울리는 중이면**(안드로이드, `AndroidAlarm().isRinging(id)`) 먼저 `Alarm.stop` 하지 않고 Dart `scheduled` 에서만 뺀 뒤 호스트 `setAlarm` 에 맡긴다. 호스트 `setAlarm` 은 `clearsForReplace(id, tracked, ringing)` — 이 프로세스가 건 id 이거나 **울리는 중인** id — 이면 `clearForReplace` → `silenceRing` 으로 조용히 하고 `snoozed` 를 남긴다. 울리지 않는 같은 id · 같은 초 교체는 원본대로 먼저 멈춘다 | 앱 울림 화면의 스누즈(`AlarmUseCase.snooze` → `Alarm.set`)가 먼저 `stopAlarm` → `handleStopAlarmCommand` 를 지나 `stopped` 로 기록되고 `snoozed` 는 남지 않았다. 울리는 알람은 앱 프로세스가 다시 떴을 수 있어(전체 화면 인텐트) 메모리의 `alarmIds` 만으로는 교체를 놓친다. 덤으로 호스트의 `alarmStopped` 콜백이 `set` 의 저장과 경쟁하지 않는다. 같은 초 교체는 앱이 `allowSameSecondScheduling: true` 라 지나지 않는다 |
| QA 울림 화면 잔상 | `lib/alarm.dart`(`alarmRang` · `_alarmStopped`) · 앱 `test/third_party/alarm/alarm_stopped_test.dart` | 호스트의 울림 · 끔 콜백이 Dart 대체 타이머(`PlatformTimers.stopAlarm`)도 지운다 — `Alarm.stop` 이 이미 하던 일 | 앱에서 건 알람은 대체 타이머와 포그라운드 구독을 함께 건다. 백그라운드로 가면 타이머만 지우고 구독은 남아, 알림으로 끈 뒤 앱으로 돌아오면 호스트가 "안 울림" 이라 하는 알람의 지난 시각으로 타이머를 다시 걸어 ~1초 뒤 `alarmRang` 을 불렀다. `ringing` 에 다시 들어가 꺼진 알람의 울림 화면이 다시 떴다(에뮬레이터 QA 2026-10-08) |
| QA 잠금 위 울림 화면 | `android/…/alarm/AlarmService.kt`(`currentRingIntent` · `ringActivityIntent`) | 지금 울리는 알람의 `ACTION_RING` 인텐트(같은 extra)를 `AlarmService.currentRingIntent` 로 읽게 한다. 포그라운드 시작 뒤 채우고, 그 알람이 멈추거나 서비스가 내려가면 null | 앱의 울림 액티비티(`AlarmRingActivity`)가 알림 · 앱 · 자동 멈춤으로 끝난 울림을 보고 닫히고, 줄 서 있던 다음 알람으로 바뀌도록. 원본은 여는 순간의 extra 만 준다 |
