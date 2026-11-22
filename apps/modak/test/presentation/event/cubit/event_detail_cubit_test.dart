import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/event/entity/event_attendee.dart';
import 'package:modak/domain/event/entity/modak_event.dart';
import 'package:modak/domain/group/entity/group.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/presentation/event/cubit/event_detail_cubit.dart';
import 'package:modak/presentation/event/cubit/event_detail_state.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';

final now = DateTime(2026, 11, 22, 12);

ModakEvent eventOf({
  String? hostId = 'u2',
  bool attending = false,
  int count = 2,
  int? capacity = 8,
  bool canceled = false,
  DateTime? startsAt,
}) => ModakEvent(
  id: 'e1',
  groupId: 'g1',
  title: '한강 러닝',
  startsAt: startsAt ?? DateTime(2026, 11, 23, 10),
  place: '망원',
  capacity: capacity,
  attendeeCount: count,
  attendingByMe: attending,
  hostId: hostId,
  hostNickname: '가람',
  isCanceled: canceled,
);

Group groupOf({GroupRole role = GroupRole.member}) => Group(
  id: 'g1',
  name: '마포 러닝',
  interestSlug: 'running',
  interestLabel: '러닝',
  region: '마포',
  memberLimit: 10,
  memberCount: 3,
  isMember: true,
  myRole: role,
  isClosed: false,
  createdAt: DateTime(2026, 11, 1),
);

final attendees = [
  EventAttendee(userId: 'u2', nickname: '가람', joinedAt: DateTime(2026, 11, 22)),
];

void main() {
  late MockEventUseCase events;
  late MockGroupUseCase groups;
  late MockAuthUseCase auth;
  const full = Failure.validation(failureCode: FailureCode.eventFull);

  EventDetailCubit build() =>
      EventDetailCubit(events, groups, auth, FixedClock(now), 'e1');

  void stubEvent(ModakEvent event) =>
      when(() => events.fetch('e1')).thenAnswer((_) async => Ok(event));

  setUp(() {
    events = MockEventUseCase();
    groups = MockGroupUseCase();
    auth = MockAuthUseCase();
    when(() => auth.currentUserId).thenReturn('me');
    when(() => events.attendees('e1')).thenAnswer((_) async => Ok(attendees));
    when(() => groups.fetch('g1')).thenAnswer((_) async => Ok(groupOf()));
  });

  EventDetailLoaded loadedOf(EventDetailCubit cubit) =>
      cubit.state as EventDetailLoaded;

  group('불 끄기 권한', () {
    blocTest<EventDetailCubit, EventDetailState>(
      '연 사람은 끌 수 있다',
      setUp: () => stubEvent(eventOf(hostId: 'me')),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        const EventDetailState.loading(),
        EventDetailState.loaded(
          event: eventOf(hostId: 'me'),
          attendees: attendees,
          hasStarted: false,
          canCancel: true,
        ),
      ],
    );

    blocTest<EventDetailCubit, EventDetailState>(
      '모닥지기는 남의 불도 끌 수 있다',
      setUp: () {
        stubEvent(eventOf());
        when(
          () => groups.fetch('g1'),
        ).thenAnswer((_) async => Ok(groupOf(role: GroupRole.owner)));
      },
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(loadedOf(cubit).canCancel, isTrue),
    );

    blocTest<EventDetailCubit, EventDetailState>(
      '그냥 멤버는 끌 수 없다',
      setUp: () => stubEvent(eventOf()),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(loadedOf(cubit).canCancel, isFalse),
    );

    blocTest<EventDetailCubit, EventDetailState>(
      '시작한 불은 연 사람도 끌 수 없고 주 버튼도 없다',
      setUp: () =>
          stubEvent(eventOf(hostId: 'me', attending: true, startsAt: now)),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        final state = loadedOf(cubit);
        expect(state.hasStarted, isTrue);
        expect(state.canCancel, isFalse);
        expect(state.primaryAction, EventPrimaryAction.none);
      },
    );
  });

  group('주 버튼', () {
    EventPrimaryAction actionFor(ModakEvent event) => EventDetailLoaded(
      event: event,
      attendees: const [],
      hasStarted: false,
      canCancel: false,
    ).primaryAction;

    test('참여 전 → 참여하기, 참여 중 → 참여 취소', () {
      expect(actionFor(eventOf()), EventPrimaryAction.attend);
      expect(actionFor(eventOf(attending: true)), EventPrimaryAction.leave);
    });

    test('정원이 찼으면 참여 전엔 비활성, 참여 중이면 취소는 된다', () {
      expect(
        actionFor(eventOf(count: 8, capacity: 8)),
        EventPrimaryAction.full,
      );
      expect(
        actionFor(eventOf(count: 8, capacity: 8, attending: true)),
        EventPrimaryAction.leave,
      );
      expect(
        actionFor(eventOf(capacity: null, count: 99)),
        EventPrimaryAction.attend,
      );
    });

    test('꺼진 불은 참여하지 않았으면 버튼 없음', () {
      expect(actionFor(eventOf(canceled: true)), EventPrimaryAction.none);
    });

    test('꺼진 불이어도 시작 전이고 참여 중이면 참여 취소', () {
      expect(
        actionFor(eventOf(canceled: true, attending: true)),
        EventPrimaryAction.leave,
      );
    });
  });

  blocTest<EventDetailCubit, EventDetailState>(
    '참여하면 다시 읽어 참여 중으로',
    setUp: () {
      var attended = false;
      when(() => events.fetch('e1')).thenAnswer(
        (_) async => Ok(eventOf(attending: attended, count: attended ? 3 : 2)),
      );
      when(() => events.attend('e1')).thenAnswer((_) async {
        attended = true;
        return const Ok(null);
      });
    },
    build: build,
    act: (cubit) async {
      await cubit.load();
      expect(await cubit.attend(), isNull);
    },
    verify: (cubit) {
      final state = loadedOf(cubit);
      expect(state.event.attendingByMe, isTrue);
      expect(state.event.attendeeCount, 3);
      expect(state.busy, isFalse);
    },
  );

  blocTest<EventDetailCubit, EventDetailState>(
    '참여 취소도 다시 읽는다',
    setUp: () {
      stubEvent(eventOf(attending: true));
      when(() => events.leave('e1')).thenAnswer((_) async => const Ok(null));
    },
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.leave();
    },
    verify: (_) {
      verify(() => events.leave('e1')).called(1);
      verify(() => events.fetch('e1')).called(2);
    },
  );

  blocTest<EventDetailCubit, EventDetailState>(
    '정원이 차 거부되면 실패를 돌려주고 다시 읽어 맞춘다',
    setUp: () {
      stubEvent(eventOf());
      when(() => events.attend('e1')).thenAnswer((_) async => const Err(full));
    },
    build: build,
    act: (cubit) async {
      await cubit.load();
      stubEvent(eventOf(count: 8, capacity: 8));
      expect(await cubit.attend(), full);
    },
    verify: (cubit) =>
        expect(loadedOf(cubit).primaryAction, EventPrimaryAction.full),
  );

  blocTest<EventDetailCubit, EventDetailState>(
    '불 끄기 — 꺼진 불로 바꾸고 더는 끌 수 없다',
    setUp: () {
      stubEvent(eventOf(hostId: 'me'));
      when(() => events.cancel('e1')).thenAnswer((_) async => const Ok(null));
    },
    build: build,
    act: (cubit) async {
      await cubit.load();
      expect(await cubit.cancel(), isNull);
    },
    verify: (cubit) {
      final state = loadedOf(cubit);
      expect(state.event.isCanceled, isTrue);
      expect(state.canCancel, isFalse);
    },
  );

  blocTest<EventDetailCubit, EventDetailState>(
    '권한이 없으면 불 끄기를 묻지 않는다',
    setUp: () => stubEvent(eventOf()),
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.cancel();
    },
    verify: (_) => verifyNever(() => events.cancel(any())),
  );

  blocTest<EventDetailCubit, EventDetailState>(
    '불을 못 읽으면 failed',
    setUp: () => when(() => events.fetch('e1')).thenAnswer(
      (_) async =>
          const Err(Failure.notFound(failureCode: FailureCode.targetNotFound)),
    ),
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => const [
      EventDetailState.loading(),
      EventDetailState.failed(
        Failure.notFound(failureCode: FailureCode.targetNotFound),
      ),
    ],
  );
}
