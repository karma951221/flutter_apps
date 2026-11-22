import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/data/common/keyset_cursor.dart';
import 'package:modak/data/event/supabase_event_repository.dart';
import 'package:modak/domain/event/entity/event_attendee.dart';
import 'package:modak/domain/event/entity/event_draft.dart';
import 'package:modak/domain/event/entity/modak_event.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/fakes.dart';
import '../../support/mocks.dart';

final _now = DateTime.utc(2026, 11, 22, 12);

Map<String, dynamic> _row(
  String id, {
  String startsAt = '2026-11-23T10:00:00+00:00',
  String? canceledAt,
  int? capacity = 8,
}) => {
  'id': id,
  'group_id': 'g1',
  'host_id': 'u1',
  'title': '한강 러닝',
  'description': null,
  'starts_at': startsAt,
  'place': '망원',
  'capacity': capacity,
  'created_at': '2026-11-22T09:00:00+00:00',
  'canceled_at': canceledAt,
  'host_nickname': '모닥이',
  'attendee_count': 3,
  'attending_by_me': true,
};

void main() {
  late MockEventGateway gateway;
  late SupabaseEventRepository repository;

  setUpAll(
    () => registerFallbackValue(KeysetCursor(at: DateTime(2026), id: '')),
  );

  setUp(() {
    gateway = MockEventGateway();
    repository = SupabaseEventRepository(gateway, FixedClock(_now));
    when(() => gateway.rpc(any(), any())).thenAnswer((_) async => null);
  });

  test('upcoming — Clock 의 지금을 기준으로 읽고 행을 옮긴다', () async {
    when(() => gateway.fetchUpcoming(groupId: 'g1', now: _now)).thenAnswer(
      (_) async => [_row('e1', canceledAt: '2026-11-22T11:00:00+00:00')],
    );

    expect(valueOf(await repository.upcoming('g1')), [
      ModakEvent(
        id: 'e1',
        groupId: 'g1',
        title: '한강 러닝',
        startsAt: DateTime.utc(2026, 11, 23, 10).toLocal(),
        place: '망원',
        capacity: 8,
        attendeeCount: 3,
        attendingByMe: true,
        hostId: 'u1',
        hostNickname: '모닥이',
        isCanceled: true,
      ),
    ]);
  });

  test('fetch — 보기의 한 행을 옮긴다', () async {
    when(() => gateway.fetchEvent('e1')).thenAnswer((_) async => _row('e1'));

    final event = valueOf(await repository.fetch('e1'));

    expect(event.id, 'e1');
    expect(event.attendingByMe, isTrue);
    expect(event.isCanceled, isFalse);
  });

  test('fetch — 없거나 가려진 불은 targetNotFound', () async {
    when(() => gateway.fetchEvent('x')).thenAnswer((_) async => null);

    expect(codeOf(await repository.fetch('x')), FailureCode.targetNotFound);
  });

  test('past — starts_at 으로 커서를 만든다', () async {
    when(
      () => gateway.fetchPast(groupId: 'g1', now: _now, limit: 2, before: null),
    ).thenAnswer(
      (_) async => [
        _row('e2', startsAt: '2026-11-20T10:00:00+00:00'),
        _row('e1', startsAt: '2026-11-19T10:00:00+00:00'),
      ],
    );

    final page = valueOf(await repository.past('g1', limit: 1));

    expect(page.items.single.id, 'e2');
    expect(
      KeysetCursor.decode(page.nextCursor),
      KeysetCursor(at: DateTime.utc(2026, 11, 20, 10), id: 'e2'),
    );
  });

  test('create — 시각은 UTC 로 넘기고 id 를 돌려준다', () async {
    when(
      () => gateway.rpc('modak_create_event', any()),
    ).thenAnswer((_) async => 'e9');
    final startsAt = DateTime.utc(2026, 11, 23, 10);

    final id = valueOf(
      await repository.create(
        'g1',
        EventDraft(
          title: '한강 러닝',
          startsAt: startsAt.toLocal(),
          place: '망원',
          capacity: 6,
        ),
      ),
    );

    expect(id, 'e9');
    verify(
      () => gateway.rpc('modak_create_event', {
        'p_group_id': 'g1',
        'p_title': '한강 러닝',
        'p_description': null,
        'p_starts_at': '2026-11-23T10:00:00.000Z',
        'p_place': '망원',
        'p_capacity': 6,
      }),
    ).called(1);
  });

  test('attend · leave · cancel RPC', () async {
    await repository.attend('e1');
    await repository.leave('e1');
    await repository.cancel('e1');

    verifyInOrder([
      () => gateway.rpc('modak_attend_event', {'p_event_id': 'e1'}),
      () => gateway.rpc('modak_leave_event', {'p_event_id': 'e1'}),
      () => gateway.rpc('modak_cancel_event', {'p_event_id': 'e1'}),
    ]);
  });

  final errors = {
    'event_full': FailureCode.eventFull,
    'event_started': FailureCode.eventStarted,
    'event_canceled': FailureCode.eventCanceled,
    'not_member': FailureCode.groupNotMember,
    'group_closed': FailureCode.groupClosed,
    'not_found': FailureCode.targetNotFound,
  };
  for (final entry in errors.entries) {
    test('attend 거부 ${entry.key} → ${entry.value.name}', () async {
      when(
        () => gateway.rpc('modak_attend_event', any()),
      ).thenThrow(PostgrestException(message: entry.key, code: 'P0001'));

      expect(codeOf(await repository.attend('e1')), entry.value);
    });
  }

  test('create 거부 starts_in_past · 남의 불 끄기 42501', () async {
    when(() => gateway.rpc('modak_create_event', any())).thenThrow(
      const PostgrestException(message: 'starts_in_past', code: 'P0001'),
    );
    expect(
      codeOf(
        await repository.create(
          'g1',
          EventDraft(title: 'ab', startsAt: _now, place: 'x'),
        ),
      ),
      FailureCode.eventStartsInPast,
    );

    when(
      () => gateway.rpc('modak_cancel_event', any()),
    ).thenThrow(const PostgrestException(message: 'denied', code: '42501'));
    expect(
      codeOf(await repository.cancel('e1')),
      FailureCode.forbiddenOrDeleted,
    );
  });

  test('attendees — profiles 를 붙여 옮긴다', () async {
    when(() => gateway.fetchAttendees('e1')).thenAnswer(
      (_) async => [
        {
          'user_id': 'u1',
          'joined_at': '2026-11-22T09:00:00+00:00',
          'profiles': {'nickname': '모닥이', 'avatar_url': 'https://a'},
        },
        {
          'user_id': 'u2',
          'joined_at': '2026-11-22T09:30:00+00:00',
          'profiles': null,
        },
      ],
    );

    expect(valueOf(await repository.attendees('e1')), [
      EventAttendee(
        userId: 'u1',
        nickname: '모닥이',
        avatarUrl: 'https://a',
        joinedAt: DateTime.utc(2026, 11, 22, 9).toLocal(),
      ),
      EventAttendee(
        userId: 'u2',
        nickname: '',
        joinedAt: DateTime.utc(2026, 11, 22, 9, 30).toLocal(),
      ),
    ]);
  });
}
