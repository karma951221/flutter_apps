import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/data/profile/supabase_profile_repository.dart';
import 'package:modak/domain/profile/entity/interest.dart';
import 'package:modak/domain/profile/entity/modak_profile.dart';
import 'package:modak/domain/profile/entity/profile_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/fakes.dart';
import '../../support/mocks.dart';

void main() {
  late MockProfileGateway gateway;
  late SupabaseProfileRepository repository;

  setUp(() {
    gateway = MockProfileGateway();
    repository = SupabaseProfileRepository(gateway);
    when(() => gateway.currentUserId).thenReturn('u1');
  });

  group('fetchMine', () {
    test('로그인하지 않았으면 null', () async {
      when(() => gateway.currentUserId).thenReturn(null);

      expect(valueOf(await repository.fetchMine()), isNull);
    });

    test('profiles 와 modak_profiles 를 합친다', () async {
      when(() => gateway.fetchProfile('u1')).thenAnswer(
        (_) async => {'id': 'u1', 'nickname': '모닥이', 'avatar_url': 'https://a'},
      );
      when(() => gateway.fetchModakProfile('u1')).thenAnswer(
        (_) async => {
          'bio': '달리기 좋아해요',
          'region': '서울 마포구',
          'interests': ['running', 'cafe'],
          'age_confirmed_at': '2026-11-22T00:00:00+00:00',
        },
      );

      expect(
        valueOf(await repository.fetchMine()),
        const ModakProfile(
          userId: 'u1',
          nickname: '모닥이',
          avatarUrl: 'https://a',
          bio: '달리기 좋아해요',
          region: '서울 마포구',
          interests: ['running', 'cafe'],
          ageConfirmed: true,
        ),
      );
    });

    test('modak_profiles 가 없으면 ageConfirmed=false', () async {
      when(
        () => gateway.fetchProfile('u1'),
      ).thenAnswer((_) async => {'id': 'u1', 'nickname': '모닥이'});
      when(() => gateway.fetchModakProfile('u1')).thenAnswer((_) async => null);

      expect(
        valueOf(await repository.fetchMine()),
        const ModakProfile(userId: 'u1', nickname: '모닥이'),
      );
    });
  });

  test('fetch — profiles 가 없으면 targetNotFound', () async {
    when(() => gateway.fetchProfile('x')).thenAnswer((_) async => null);
    when(() => gateway.fetchModakProfile('x')).thenAnswer((_) async => null);

    expect(codeOf(await repository.fetch('x')), FailureCode.targetNotFound);
  });

  group('save', () {
    test('RPC 파라미터', () async {
      when(() => gateway.upsertProfile(any())).thenAnswer((_) async {});

      await repository.save(
        const ProfileDraft(
          bio: '안녕',
          region: '서울',
          interests: ['running'],
          ageConfirmed: true,
        ),
      );

      verify(
        () => gateway.upsertProfile({
          'p_bio': '안녕',
          'p_region': '서울',
          'p_interests': ['running'],
          'p_age_confirmed': true,
        }),
      ).called(1);
    });

    test('invalid_interest 는 interestInvalid', () async {
      when(() => gateway.upsertProfile(any())).thenThrow(
        const PostgrestException(message: 'invalid_interest', code: '22023'),
      );

      expect(
        codeOf(await repository.save(const ProfileDraft(interests: ['nope']))),
        FailureCode.interestInvalid,
      );
    });
  });

  test('interests 는 행을 옮긴다', () async {
    when(() => gateway.fetchInterests()).thenAnswer(
      (_) async => [
        {'slug': 'running', 'label': '러닝'},
        {'slug': 'hiking', 'label': '등산'},
      ],
    );

    expect(valueOf(await repository.interests()), const [
      Interest(slug: 'running', label: '러닝'),
      Interest(slug: 'hiking', label: '등산'),
    ]);
  });

  group('프로필 사진', () {
    setUpAll(() => registerFallbackValue(Uint8List(0)));

    const base = 'https://x.supabase.co/storage/v1/object/public/avatars';

    test('uploadAvatar 는 {내 id}/{임의 이름} 에 올리고 공개 URL 을 돌려준다', () async {
      when(
        () => gateway.uploadAvatar(
          any(),
          any(),
          contentType: any(named: 'contentType'),
        ),
      ).thenAnswer((call) async => '$base/${call.positionalArguments.first}');

      final url = valueOf(await repository.uploadAvatar(testImage()));

      expect(url, matches(RegExp('^$base/u1/[A-Za-z0-9._-]+\\.webp\$')));
    });

    test('로그인하지 않았으면 올리지 않고 authenticationRequired', () async {
      when(() => gateway.currentUserId).thenReturn(null);

      expect(
        codeOf(await repository.uploadAvatar(testImage())),
        FailureCode.authenticationRequired,
      );
      expect(
        codeOf(await repository.setAvatar('x')),
        FailureCode.authenticationRequired,
      );
    });

    test('setAvatar 는 내 행의 avatar_url 을 바꾼다(null 이면 지운다)', () async {
      when(
        () => gateway.updateAvatarUrl(any(), any()),
      ).thenAnswer((_) async {});

      await repository.setAvatar('$base/u1/a.webp');
      await repository.setAvatar(null);

      verify(() => gateway.updateAvatarUrl('u1', '$base/u1/a.webp')).called(1);
      verify(() => gateway.updateAvatarUrl('u1', null)).called(1);
    });

    test('removeAvatar 는 우리 버킷 URL 의 경로만 지우고 실패를 삼킨다', () async {
      when(
        () => gateway.removeAvatars(any()),
      ).thenThrow(const StorageException('gone'));

      await repository.removeAvatar('$base/u1/a.webp');
      await repository.removeAvatar('https://elsewhere.example/a.png');

      verify(() => gateway.removeAvatars(['u1/a.webp'])).called(1);
      verifyNoMoreInteractions(gateway);
    });
  });
}
