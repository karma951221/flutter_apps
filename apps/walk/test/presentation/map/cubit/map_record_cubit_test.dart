import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/location/entity/record_interval.dart';
import 'package:walk/data/location/background_location_access.dart';
import 'package:walk/domain/location/entity/record_mode.dart';
import 'package:walk/domain/location/entity/record_retention.dart';
import 'package:walk/domain/location/recorder/location_recorder.dart';
import 'package:walk/domain/location/recorder/recorder_status.dart';
import 'package:walk/domain/location/repository/location_preferences.dart';
import 'package:walk/domain/location/repository/location_repository.dart';
import 'package:walk/presentation/map/cubit/map_record_cubit.dart';

class _MockRecorder extends Mock implements LocationRecorder {}

class _MockAccess extends Mock implements BackgroundLocationAccess {}

class _MockPrefs extends Mock implements LocationPreferences {}

class _MockRepository extends Mock implements LocationRepository {}

void main() {
  late _MockRecorder recorder;
  late _MockAccess access;
  late _MockPrefs prefs;
  late _MockRepository repository;
  late MapRecordCubit cubit;

  setUpAll(() {
    registerFallbackValue(RecordMode.normal);
    registerFallbackValue(const RecordInterval.normal());
    registerFallbackValue(RecordRetention.never);
  });

  setUp(() {
    recorder = _MockRecorder();
    access = _MockAccess();
    prefs = _MockPrefs();
    repository = _MockRepository();
    when(() => prefs.retention).thenReturn(RecordRetention.never);
    when(() => prefs.setRetention(any())).thenAnswer((_) async {});
    when(
      () => recorder.status(),
    ).thenAnswer((_) async => const RecorderStatus.off());
    when(() => recorder.start(any())).thenAnswer((_) async {});
    when(() => recorder.stop()).thenAnswer((_) async {});
    when(() => recorder.setInterval(any())).thenAnswer((_) async {});
    when(() => access.check()).thenAnswer((_) async => AlwaysAccess.denied);
    when(() => access.request()).thenAnswer((_) async => AlwaysAccess.granted);
    when(() => access.hasActivityRecognition()).thenAnswer((_) async => true);
    when(() => access.hasNotification()).thenAnswer((_) async => true);
    when(() => repository.deleteAll()).thenAnswer((_) async {});
    when(() => recorder.clearInbox()).thenAnswer((_) async {});
    when(() => repository.hasAnyPoint()).thenAnswer((_) async => true);
    cubit = MapRecordCubit(recorder, access, prefs, repository);
  });

  tearDown(() => cubit.close());

  test('enable starts normal when always granted', () async {
    when(() => recorder.status()).thenAnswer(
      (_) async =>
          const RecorderStatus.running(RecordMode.normal, stillDetection: true),
    );

    await cubit.enable();

    verify(() => recorder.start(RecordMode.normal)).called(1);
    expect(
      cubit.state.status,
      const RecorderStatus.running(RecordMode.normal, stillDetection: true),
    );
    expect(cubit.state.access, AlwaysAccess.granted);
    expect(cubit.state.busy, isFalse);
  });

  test('enable does not start when needsSettings', () async {
    when(
      () => access.request(),
    ).thenAnswer((_) async => AlwaysAccess.needsSettings);

    await cubit.enable();

    verifyNever(() => recorder.start(any()));
    expect(cubit.state.access, AlwaysAccess.needsSettings);
    expect(cubit.state.status, const RecorderStatus.off());
  });

  test('enable starts even when activity recognition denied', () async {
    when(() => access.hasActivityRecognition()).thenAnswer((_) async => false);
    when(() => recorder.status()).thenAnswer(
      (_) async => const RecorderStatus.running(
        RecordMode.normal,
        stillDetection: false,
      ),
    );

    await cubit.enable();

    verify(() => recorder.start(RecordMode.normal)).called(1);
    expect(
      cubit.state.status,
      const RecorderStatus.running(RecordMode.normal, stillDetection: false),
    );
    expect(cubit.state.activityRecognition, isFalse);
  });

  test('setInterval switches interval', () async {
    when(() => recorder.status()).thenAnswer(
      (_) async =>
          const RecorderStatus.running(RecordMode.dense, stillDetection: true),
    );
    await cubit.load();

    await cubit.setInterval(const RecordInterval.fixed(10));

    verify(
      () => recorder.setInterval(const RecordInterval.fixed(10)),
    ).called(1);
    expect(
      cubit.state.status,
      const RecorderStatus.running(RecordMode.dense, stillDetection: true),
    );
  });

  test('setInterval does nothing while off', () async {
    await cubit.setInterval(const RecordInterval.fixed(5));

    verifyNever(() => recorder.setInterval(any()));
  });

  test('disable stops and goes off', () async {
    when(() => recorder.status()).thenAnswer(
      (_) async =>
          const RecorderStatus.running(RecordMode.normal, stillDetection: true),
    );
    await cubit.load();

    await cubit.disable();

    verify(() => recorder.stop()).called(1);
    expect(cubit.state.status, const RecorderStatus.off());
  });

  test('load reports blocked when always permission revoked', () async {
    when(
      () => recorder.status(),
    ).thenAnswer((_) async => const RecorderStatus.blocked(RecordMode.normal));

    await cubit.load();

    expect(cubit.state.status, const RecorderStatus.blocked(RecordMode.normal));
  });

  test('load reads the checked always permission when never enabled', () async {
    when(() => access.check()).thenAnswer((_) async => AlwaysAccess.granted);

    await cubit.load();

    expect(cubit.state.access, AlwaysAccess.granted);
  });

  test('load refreshes access after it changes in system settings', () async {
    await cubit.load();
    expect(cubit.state.access, AlwaysAccess.denied);

    when(() => access.check()).thenAnswer((_) async => AlwaysAccess.granted);
    await cubit.load();

    expect(cubit.state.access, AlwaysAccess.granted);
  });

  test('openBatterySettings goes through the recorder channel', () async {
    when(() => recorder.openBatterySettings()).thenAnswer((_) async {});

    await cubit.openBatterySettings();

    verify(() => recorder.openBatterySettings()).called(1);
  });

  test('setRetention saves and updates state', () async {
    await cubit.setRetention(RecordRetention.oneYear);

    verify(() => prefs.setRetention(RecordRetention.oneYear)).called(1);
    expect(cubit.state.retention, RecordRetention.oneYear);
  });

  test('load reports whether any point is stored', () async {
    expect(cubit.state.loaded, isFalse);
    when(() => repository.hasAnyPoint()).thenAnswer((_) async => false);

    await cubit.load();

    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.hasPoints, isFalse);
  });

  test('load failure still marks loaded and keeps state', () async {
    when(() => recorder.status()).thenThrow(Exception('channel'));

    await cubit.load();

    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.hasPoints, isNull);
    expect(cubit.state.status, const RecorderStatus.off());
  });

  test('deleteAll clears the repository', () async {
    await cubit.load();
    expect(cubit.state.hasPoints, isTrue);

    await cubit.deleteAll();

    expect(cubit.state.hasPoints, isFalse);

    verify(() => repository.deleteAll()).called(1);
    expect(cubit.state.busy, isFalse);
  });

  test('deleteAll clears the native inbox before the repository', () async {
    await cubit.deleteAll();

    // 순서가 거꾸로면 지운 뒤 다음 수거가 inbox 의 점을 다시 들여온다.
    verifyInOrder([() => recorder.clearInbox(), () => repository.deleteAll()]);
  });

  test(
    'deleteAll keeps the repository when clearing the inbox fails',
    () async {
      when(() => recorder.clearInbox()).thenThrow(Exception('inbox'));
      await cubit.load();

      await expectLater(cubit.deleteAll(), throwsException);

      verifyNever(() => repository.deleteAll());
      expect(cubit.state.hasPoints, isTrue);
      expect(cubit.state.busy, isFalse);
    },
  );
}
