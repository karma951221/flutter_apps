import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/presentation/session/cubit/session_cubit.dart';
import 'package:modak/presentation/session/cubit/session_state.dart';

import '../../../support/mocks.dart';

void main() {
  late MockAuthUseCase auth;
  late StreamController<String?> users;

  const ready = ModakProfile(userId: 'u1', nickname: '모닥이', ageConfirmed: true);
  const fresh = ModakProfile(userId: 'u1', nickname: '모닥이');
  const network = Failure.network(failureCode: FailureCode.networkUnavailable);

  setUp(() {
    auth = MockAuthUseCase();
    users = StreamController<String?>();
    when(() => auth.authStateChanges()).thenAnswer((_) => users.stream);
    when(() => auth.currentUserId).thenReturn('u1');
  });
  // 듣는 쪽이 없으면 close 가 끝나지 않아 기다리지 않는다.
  tearDown(() => unawaited(users.close()));

  test('처음 상태는 unknown', () {
    expect(SessionCubit(auth).state, const SessionState.unknown());
  });

  blocTest<SessionCubit, SessionState>(
    '로그아웃 상태면 signedOut',
    build: () => SessionCubit(auth),
    act: (_) => users.add(null),
    expect: () => const [SessionState.signedOut()],
  );

  blocTest<SessionCubit, SessionState>(
    '14세 확인한 프로필이면 ready',
    setUp: () => when(
      () => auth.fetchMyProfile(),
    ).thenAnswer((_) async => const Ok(ready)),
    build: () => SessionCubit(auth),
    act: (_) => users.add('u1'),
    expect: () => const [SessionState.ready(ready)],
  );

  blocTest<SessionCubit, SessionState>(
    '14세 확인이 없으면 needsOnboarding',
    setUp: () => when(
      () => auth.fetchMyProfile(),
    ).thenAnswer((_) async => const Ok(fresh)),
    build: () => SessionCubit(auth),
    act: (_) => users.add('u1'),
    expect: () => const [SessionState.needsOnboarding(fresh)],
  );

  blocTest<SessionCubit, SessionState>(
    '첫 프로필 읽기가 실패하면 loadFailed, 다시 읽어 성공하면 ready',
    setUp: () {
      var calls = 0;
      when(() => auth.fetchMyProfile()).thenAnswer(
        (_) async => calls++ == 0 ? const Err(network) : const Ok(ready),
      );
    },
    build: () => SessionCubit(auth),
    act: (cubit) async {
      users.add('u1');
      await Future<void>.delayed(Duration.zero);
      await cubit.refresh();
    },
    expect: () => const [
      SessionState.loadFailed(network),
      SessionState.ready(ready),
    ],
  );

  blocTest<SessionCubit, SessionState>(
    '이미 ready 면 다시 읽기가 실패해도 그대로 둔다',
    setUp: () => when(
      () => auth.fetchMyProfile(),
    ).thenAnswer((_) async => const Err(network)),
    build: () => SessionCubit(auth),
    seed: () => const SessionState.ready(ready),
    act: (cubit) => cubit.refresh(),
    expect: () => const <SessionState>[],
  );

  blocTest<SessionCubit, SessionState>(
    '늦게 끝난 지난 읽기는 새 상태를 덮지 않는다',
    setUp: () {
      final slow = Completer<Result<ModakProfile?>>();
      var calls = 0;
      when(() => auth.fetchMyProfile()).thenAnswer(
        (_) => calls++ == 0 ? slow.future : Future.value(const Ok(ready)),
      );
      addTearDown(() => slow.complete(const Ok(fresh)));
    },
    build: () => SessionCubit(auth),
    act: (cubit) async {
      users.add('u1');
      await Future<void>.delayed(Duration.zero);
      await cubit.refresh();
    },
    expect: () => const [SessionState.ready(ready)],
  );

  blocTest<SessionCubit, SessionState>(
    'signOut 이 성공하면 곧바로 signedOut',
    setUp: () =>
        when(() => auth.signOut()).thenAnswer((_) async => const Ok(null)),
    build: () => SessionCubit(auth),
    seed: () => const SessionState.ready(ready),
    act: (cubit) => cubit.signOut(),
    expect: () => const [SessionState.signedOut()],
  );

  test('profile 은 ready · needsOnboarding 의 프로필', () {
    final cubit = SessionCubit(auth)..emit(const SessionState.ready(ready));
    expect(cubit.profile, ready);
    cubit.emit(const SessionState.signedOut());
    expect(cubit.profile, isNull);
  });
}
