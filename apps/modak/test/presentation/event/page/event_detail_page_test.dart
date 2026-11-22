import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/event/entity/event_attendee.dart';
import 'package:modak/domain/event/entity/modak_event.dart';
import 'package:modak/domain/group/entity/group.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/presentation/event/cubit/event_detail_cubit.dart';
import 'package:modak/presentation/event/page/event_detail_page.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';
import '../../../support/pump_app.dart';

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

void main() {
  late MockEventUseCase events;
  late MockGroupUseCase groups;
  late MockAuthUseCase auth;
  late List<String> openedUsers;
  late int cancelled;

  setUp(() {
    events = MockEventUseCase();
    groups = MockGroupUseCase();
    auth = MockAuthUseCase();
    openedUsers = [];
    cancelled = 0;
    when(() => auth.currentUserId).thenReturn('me');
    when(() => events.attendees('e1')).thenAnswer(
      (_) async => Ok([
        EventAttendee(
          userId: 'u2',
          nickname: '가람',
          joinedAt: DateTime(2026, 11, 22),
        ),
      ]),
    );
    when(() => groups.fetch('g1')).thenAnswer(
      (_) async => Ok(
        Group(
          id: 'g1',
          name: '마포 러닝',
          interestSlug: 'running',
          interestLabel: '러닝',
          region: '마포',
          memberLimit: 10,
          memberCount: 3,
          isMember: true,
          myRole: GroupRole.member,
          isClosed: false,
          createdAt: DateTime(2026, 11, 1),
        ),
      ),
    );
    getIt.registerFactoryParam<EventDetailCubit, String, dynamic>(
      (id, _) => EventDetailCubit(events, groups, auth, FixedClock(now), id),
    );
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester tester, ModakEvent event) async {
    when(() => events.fetch('e1')).thenAnswer((_) async => Ok(event));
    await pumpApp(
      tester,
      EventDetailPage(
        eventId: 'e1',
        onOpenUser: openedUsers.add,
        onCancelled: () => cancelled++,
      ),
    );
  }

  testWidgets('때 · 곳 · 연 사람 · 참여자를 보이고 사람을 누르면 연다', (tester) async {
    await pump(tester, eventOf());

    expect(find.text('한강 러닝'), findsOneWidget);
    expect(find.text('망원'), findsOneWidget);
    expect(find.text('2/8명'), findsOneWidget);
    await tester.tap(find.byKey(const Key('attendee-u2')));
    await tester.tap(find.byKey(const Key('event-host')));
    expect(openedUsers, ['u2', 'u2']);
  });

  testWidgets('참여 전이면 참여하기, 누르면 참여한다', (tester) async {
    when(() => events.attend('e1')).thenAnswer((_) async => const Ok(null));
    await pump(tester, eventOf());

    expect(find.byKey(const Key('event-leave')), findsNothing);
    await tester.tap(find.byKey(const Key('event-attend')));
    await tester.pumpAndSettle();

    verify(() => events.attend('e1')).called(1);
    expect(find.text('참여했어요'), findsOneWidget);
  });

  testWidgets('참여 중이면 참여 취소', (tester) async {
    await pump(tester, eventOf(attending: true));

    expect(find.byKey(const Key('event-leave')), findsOneWidget);
    expect(find.byKey(const Key('event-attend')), findsNothing);
  });

  testWidgets('정원이 찼으면 비활성 "자리가 다 찼어요"', (tester) async {
    await pump(tester, eventOf(count: 8, capacity: 8));

    final button = tester.widget<AppButton>(
      find.byKey(const Key('event-full')),
    );
    expect(button.onPressed, isNull);
    expect(find.text('자리가 다 찼어요'), findsOneWidget);
  });

  testWidgets('시작한 불은 버튼이 없다', (tester) async {
    await pump(tester, eventOf(attending: true, startsAt: now));

    expect(find.byKey(const Key('event-attend')), findsNothing);
    expect(find.byKey(const Key('event-leave')), findsNothing);
    expect(find.text(EventDetailPage.startedMessage), findsOneWidget);
  });

  testWidgets('꺼진 불은 띠를 보이고 버튼이 없다', (tester) async {
    await pump(tester, eventOf(canceled: true));

    expect(find.byKey(const Key('event-canceled-banner')), findsOneWidget);
    expect(find.byKey(const Key('event-attend')), findsNothing);
    expect(find.byKey(const Key('event-leave')), findsNothing);
  });

  testWidgets('꺼진 불에 참여 중이면 띠와 함께 참여 취소를 보인다', (tester) async {
    await pump(tester, eventOf(canceled: true, attending: true));

    expect(find.byKey(const Key('event-canceled-banner')), findsOneWidget);
    expect(find.byKey(const Key('event-leave')), findsOneWidget);
  });

  testWidgets('그냥 멤버의 더보기에는 신고만', (tester) async {
    await pump(tester, eventOf());

    await tester.tap(find.byKey(const Key('event-menu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('event-menu-report')), findsOneWidget);
    expect(find.byKey(const Key('event-menu-cancel')), findsNothing);
  });

  testWidgets('연 사람은 확인 뒤 불을 끄고 화면을 닫는다', (tester) async {
    when(() => events.cancel('e1')).thenAnswer((_) async => const Ok(null));
    await pump(tester, eventOf(hostId: 'me'));

    await tester.tap(find.byKey(const Key('event-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-menu-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('불을 끌까요?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '불 끄기'));
    await tester.pumpAndSettle();

    verify(() => events.cancel('e1')).called(1);
    expect(cancelled, 1);
  });
}
