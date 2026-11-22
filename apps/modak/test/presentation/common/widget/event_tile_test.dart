import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/domain/event/entity/modak_event.dart';
import 'package:modak/presentation/common/widget/event_tile.dart';

import '../../../support/pump_app.dart';

final now = DateTime(2026, 11, 22, 12);

ModakEvent eventOf({bool canceled = false, DateTime? startsAt}) => ModakEvent(
  id: 'e1',
  groupId: 'g1',
  title: '한강 러닝',
  startsAt: startsAt ?? DateTime(2026, 11, 23, 10),
  place: '망원',
  capacity: 8,
  attendeeCount: 3,
  attendingByMe: true,
  isCanceled: canceled,
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    ModakEvent event, {
    String? groupName,
  }) => pumpApp(
    tester,
    Scaffold(
      body: EventTile(
        event: event,
        now: now,
        groupName: groupName,
        onTap: () {},
      ),
    ),
  );

  testWidgets('다가오는 불은 불씨 점 · 참여 중', (tester) async {
    await pump(tester, eventOf());

    expect(find.byKey(const Key('event-tile-ember')), findsOneWidget);
    expect(find.text(EventTile.attendingLabel), findsOneWidget);
    expect(find.textContaining('3/8명'), findsOneWidget);
  });

  testWidgets('꺼진 불은 점 없이 "꺼진 불"', (tester) async {
    await pump(tester, eventOf(canceled: true));

    expect(find.byKey(const Key('event-tile-ember')), findsNothing);
    expect(find.textContaining(EventTile.canceledLabel), findsOneWidget);
    expect(find.text(EventTile.attendingLabel), findsNothing);
  });

  testWidgets('시작한 불은 점이 없다', (tester) async {
    await pump(tester, eventOf(startsAt: now));

    expect(find.byKey(const Key('event-tile-ember')), findsNothing);
  });

  testWidgets('모닥 이름을 넘기면 때 앞에 보인다(내 모닥)', (tester) async {
    await pump(tester, eventOf(), groupName: '망원 러닝 모닥');

    expect(
      find.textContaining('망원 러닝 모닥 · 11월 23일 (월) 오전 10:00'),
      findsOneWidget,
    );
  });
}
