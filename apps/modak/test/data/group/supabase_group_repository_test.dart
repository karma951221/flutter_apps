import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/data/common/keyset_cursor.dart';
import 'package:modak/data/group/supabase_group_repository.dart';
import 'package:modak/domain/group/entity/group.dart';
import 'package:modak/domain/group/entity/group_draft.dart';
import 'package:modak/domain/group/entity/group_member.dart';
import 'package:modak/domain/group/entity/group_role.dart';
import 'package:modak/domain/group/entity/group_search_query.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/fakes.dart';
import '../../support/mocks.dart';

Map<String, dynamic> _row(
  String id, {
  String createdAt = '2026-11-22T09:00:00.123456+00:00',
  String? coverPath,
  String? deletedAt,
  String? myRole,
}) => {
  'id': id,
  'owner_id': 'owner',
  'name': '마포 러닝',
  'description': '같이 뛰어요',
  'interest_slug': 'running',
  'region': '서울 마포구',
  'cover_path': coverPath,
  'member_limit': 30,
  'join_policy': 'open',
  'created_at': createdAt,
  'updated_at': createdAt,
  'deleted_at': deletedAt,
  'interest_label': '러닝',
  'owner_nickname': '모닥지기',
  'member_count': 5,
  'is_member': myRole != null,
  'my_role': myRole,
};

void main() {
  late MockGroupGateway gateway;
  late SupabaseGroupRepository repository;

  setUpAll(
    () => registerFallbackValue(KeysetCursor(at: DateTime(2026), id: '')),
  );

  setUp(() {
    gateway = MockGroupGateway();
    repository = SupabaseGroupRepository(gateway);
    when(
      () => gateway.coverUrl(any()),
    ).thenAnswer((call) => 'https://cdn/${call.positionalArguments.single}');
    when(() => gateway.rpc(any(), any())).thenAnswer((_) async => null);
  });

  void stubSearch(List<Map<String, dynamic>> rows) => when(
    () => gateway.searchGroups(
      interestSlug: any(named: 'interestSlug'),
      region: any(named: 'region'),
      keyword: any(named: 'keyword'),
      limit: any(named: 'limit'),
      before: any(named: 'before'),
    ),
  ).thenAnswer((_) async => rows);

  group('search', () {
    test('행을 Group 으로 — UTC 를 현지 시각으로, 대표사진은 공개 URL', () async {
      stubSearch([_row('g1', coverPath: 'g1/cover.webp', myRole: 'owner')]);

      final group = valueOf(
        await repository.search(const GroupSearchQuery()),
      ).items.single;

      expect(
        group,
        Group(
          id: 'g1',
          name: '마포 러닝',
          description: '같이 뛰어요',
          interestSlug: 'running',
          interestLabel: '러닝',
          region: '서울 마포구',
          coverPath: 'g1/cover.webp',
          coverUrl: 'https://cdn/g1/cover.webp',
          memberLimit: 30,
          memberCount: 5,
          isMember: true,
          myRole: GroupRole.owner,
          ownerNickname: '모닥지기',
          isClosed: false,
          createdAt: DateTime.utc(2026, 11, 22, 9, 0, 0, 123, 456).toLocal(),
        ),
      );
      expect(group.isOwner, isTrue);
    });

    test('빈 조건은 null 로, limit + 1 을 읽는다', () async {
      stubSearch([]);

      await repository.search(
        const GroupSearchQuery(
          interestSlug: 'running',
          region: '  ',
          keyword: ' 러닝 ',
        ),
        limit: 20,
      );

      verify(
        () => gateway.searchGroups(
          interestSlug: 'running',
          region: null,
          keyword: '러닝',
          limit: 21,
          before: null,
        ),
      ).called(1);
    });

    test('다음 페이지가 있으면 마지막 모닥으로 커서를 만들고, 그 커서를 다시 넘긴다', () async {
      stubSearch([
        _row('g1', createdAt: '2026-11-22T09:00:03+00:00'),
        _row('g2', createdAt: '2026-11-22T09:00:02+00:00'),
        _row('g3', createdAt: '2026-11-22T09:00:01+00:00'),
      ]);

      final page = valueOf(
        await repository.search(const GroupSearchQuery(), limit: 2),
      );
      expect(page.items.map((g) => g.id), ['g1', 'g2']);

      stubSearch([]);
      await repository.search(
        const GroupSearchQuery(),
        cursor: page.nextCursor,
        limit: 2,
      );
      verify(
        () => gateway.searchGroups(
          interestSlug: null,
          region: null,
          keyword: null,
          limit: 3,
          before: KeysetCursor(
            at: DateTime.utc(2026, 11, 22, 9, 0, 2),
            id: 'g2',
          ),
        ),
      ).called(1);
    });

    test('깨진 커서는 feedCursorInvalid', () async {
      expect(
        codeOf(
          await repository.search(const GroupSearchQuery(), cursor: '%%%'),
        ),
        FailureCode.feedCursorInvalid,
      );
    });
  });

  test('myGroups — 닫힌 모닥은 isClosed', () async {
    when(() => gateway.fetchMyGroups()).thenAnswer(
      (_) async => [
        _row('g1', myRole: 'member', deletedAt: '2026-11-22T10:00:00+00:00'),
      ],
    );

    final groups = valueOf(await repository.myGroups());

    expect(groups.single.isClosed, isTrue);
    expect(groups.single.myRole, GroupRole.member);
  });

  test('fetch — 없으면 targetNotFound', () async {
    when(() => gateway.fetchGroup('x')).thenAnswer((_) async => null);

    expect(codeOf(await repository.fetch('x')), FailureCode.targetNotFound);
  });

  group('RPC', () {
    const draft = GroupDraft(
      name: '마포 러닝',
      description: '같이',
      interestSlug: 'running',
      region: '서울 마포구',
      memberLimit: 12,
    );

    test('create 는 파라미터를 넘기고 id 를 돌려준다', () async {
      when(
        () => gateway.rpc('modak_create_group', any()),
      ).thenAnswer((_) async => 'g9');

      expect(valueOf(await repository.create(draft)), 'g9');
      verify(
        () => gateway.rpc('modak_create_group', {
          'p_name': '마포 러닝',
          'p_description': '같이',
          'p_interest_slug': 'running',
          'p_region': '서울 마포구',
          'p_member_limit': 12,
        }),
      ).called(1);
    });

    test('update 는 cover_path 까지 넘긴다', () async {
      await repository.update('g1', draft, coverPath: 'g1/cover.webp');

      verify(
        () => gateway.rpc('modak_update_group', {
          'p_group_id': 'g1',
          'p_name': '마포 러닝',
          'p_description': '같이',
          'p_interest_slug': 'running',
          'p_region': '서울 마포구',
          'p_member_limit': 12,
          'p_cover_path': 'g1/cover.webp',
        }),
      ).called(1);
    });

    test('close · join · leave · kick', () async {
      await repository.close('g1');
      await repository.join('g1');
      await repository.leave('g1');
      await repository.kick('g1', 'u2');

      verifyInOrder([
        () => gateway.rpc('modak_close_group', {'p_group_id': 'g1'}),
        () => gateway.rpc('modak_join_group', {'p_group_id': 'g1'}),
        () => gateway.rpc('modak_leave_group', {'p_group_id': 'g1'}),
        () => gateway.rpc('modak_kick_member', {
          'p_group_id': 'g1',
          'p_user_id': 'u2',
        }),
      ]);
    });

    final errors = {
      'group_full': FailureCode.groupFull,
      'banned': FailureCode.groupBanned,
      'group_closed': FailureCode.groupClosed,
      'approval_required': FailureCode.groupApprovalRequired,
      'profile_required': FailureCode.modakProfileRequired,
    };
    for (final entry in errors.entries) {
      test('join 거부 ${entry.key} → ${entry.value.name}', () async {
        when(
          () => gateway.rpc('modak_join_group', any()),
        ).thenThrow(PostgrestException(message: entry.key, code: 'P0001'));

        expect(codeOf(await repository.join('g1')), entry.value);
      });
    }

    test('leave 거부 owner_cannot_leave', () async {
      when(() => gateway.rpc('modak_leave_group', any())).thenThrow(
        const PostgrestException(message: 'owner_cannot_leave', code: 'P0001'),
      );

      expect(
        codeOf(await repository.leave('g1')),
        FailureCode.groupOwnerCannotLeave,
      );
    });

    test('update 거부 limit_below_members · 남의 모닥 42501', () async {
      when(() => gateway.rpc('modak_update_group', any())).thenThrow(
        const PostgrestException(message: 'limit_below_members', code: 'P0001'),
      );
      expect(
        codeOf(await repository.update('g1', draft, coverPath: null)),
        FailureCode.groupLimitBelowMembers,
      );

      when(() => gateway.rpc('modak_update_group', any())).thenThrow(
        const PostgrestException(message: 'not allowed', code: '42501'),
      );
      expect(
        codeOf(await repository.update('g1', draft, coverPath: null)),
        FailureCode.forbiddenOrDeleted,
      );
    });
  });

  test('members — 모닥지기가 먼저, 모르는 역할은 뺀다', () async {
    when(() => gateway.fetchMembers('g1')).thenAnswer(
      (_) async => [
        {
          'group_id': 'g1',
          'user_id': 'u1',
          'role': 'member',
          'joined_at': '2026-11-22T09:00:00+00:00',
          'nickname': '하나',
          'avatar_url': null,
          'blocked_by_me': true,
        },
        {
          'group_id': 'g1',
          'user_id': 'u0',
          'role': 'owner',
          'joined_at': '2026-11-22T10:00:00+00:00',
          'nickname': '모닥지기',
          'avatar_url': 'https://a',
          'blocked_by_me': false,
        },
        {
          'group_id': 'g1',
          'user_id': 'u9',
          'role': 'admin',
          'joined_at': '2026-11-22T11:00:00+00:00',
          'nickname': '?',
          'avatar_url': null,
          'blocked_by_me': false,
        },
      ],
    );

    expect(valueOf(await repository.members('g1')), [
      GroupMember(
        userId: 'u0',
        nickname: '모닥지기',
        avatarUrl: 'https://a',
        role: GroupRole.owner,
        joinedAt: DateTime.utc(2026, 11, 22, 10).toLocal(),
      ),
      GroupMember(
        userId: 'u1',
        nickname: '하나',
        role: GroupRole.member,
        joinedAt: DateTime.utc(2026, 11, 22, 9).toLocal(),
        blockedByMe: true,
      ),
    ]);
  });

  group('대표사진', () {
    setUpAll(() => registerFallbackValue(Uint8List(0)));

    test('uploadCover 는 {groupId}/{임의 이름}.{확장자} 에 올리고 그 경로를 돌려준다', () async {
      when(
        () => gateway.uploadCover(
          any(),
          any(),
          contentType: any(named: 'contentType'),
        ),
      ).thenAnswer((_) async {});

      final path = valueOf(await repository.uploadCover('g1', testImage()));

      expect(path, matches(RegExp(r'^g1/[A-Za-z0-9._-]+\.webp$')));
      verify(
        () => gateway.uploadCover(
          path,
          any(that: hasLength(3)),
          contentType: 'image/webp',
        ),
      ).called(1);
    });

    test('uploadCover 는 두 번 부르면 다른 이름을 만든다', () async {
      when(
        () => gateway.uploadCover(
          any(),
          any(),
          contentType: any(named: 'contentType'),
        ),
      ).thenAnswer((_) async {});

      final first = valueOf(await repository.uploadCover('g1', testImage()));
      final second = valueOf(await repository.uploadCover('g1', testImage()));

      expect(first, isNot(second));
    });

    test('uploadCover 실패는 Failure 로', () async {
      when(
        () => gateway.uploadCover(
          any(),
          any(),
          contentType: any(named: 'contentType'),
        ),
      ).thenThrow(const StorageException('denied', statusCode: '403'));

      expect(
        await repository.uploadCover('g1', testImage()),
        isA<Err<String>>(),
      );
    });

    test('removeCover 는 실패를 삼킨다', () async {
      when(
        () => gateway.removeCovers(any()),
      ).thenThrow(const StorageException('gone'));

      await repository.removeCover('g1/a.webp');

      verify(() => gateway.removeCovers(['g1/a.webp'])).called(1);
    });
  });
}
