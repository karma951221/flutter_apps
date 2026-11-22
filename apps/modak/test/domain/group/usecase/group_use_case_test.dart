import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/domain/group/entity/cover_change.dart';
import 'package:modak/domain/group/entity/created_group.dart';
import 'package:modak/domain/group/entity/group_draft.dart';
import 'package:modak/domain/group/entity/group_search_query.dart';
import 'package:modak/domain/group/usecase/group_use_case.dart';

import '../../../support/fakes.dart';
import '../../../support/mocks.dart';

void main() {
  late MockGroupRepository groups;
  late DefaultGroupUseCase useCase;

  setUpAll(() {
    registerFallbackValue(
      const GroupDraft(name: 'x', interestSlug: 'x', region: 'x'),
    );
    registerFallbackValue(const GroupSearchQuery());
    registerFallbackValue(testImage());
  });

  const draft = GroupDraft(name: '러닝', interestSlug: 'running', region: '서울');

  void stubUpdate([Result<void> result = const Ok(null)]) => when(
    () => groups.update(any(), any(), coverPath: any(named: 'coverPath')),
  ).thenAnswer((_) async => result);

  void stubUpload([Result<String> result = const Ok('g1/new.webp')]) => when(
    () => groups.uploadCover(any(), any()),
  ).thenAnswer((_) async => result);

  setUp(() {
    groups = MockGroupRepository();
    useCase = DefaultGroupUseCase(groups);
  });

  test('create 는 다듬은 입력을 넘기고, 규칙에 어긋나면 서버에 묻지 않는다', () async {
    when(() => groups.create(any())).thenAnswer((_) async => const Ok('g1'));

    expect(
      codeOf(
        await useCase.create(
          const GroupDraft(name: 'a', interestSlug: 'running', region: '서울'),
        ),
      ),
      FailureCode.groupNameLength,
    );
    verifyNever(() => groups.create(any()));

    expect(
      valueOf(
        await useCase.create(
          const GroupDraft(name: ' 러닝 ', interestSlug: 'running', region: '서울'),
        ),
      ),
      const CreatedGroup(groupId: 'g1'),
    );
    verify(
      () => groups.create(
        const GroupDraft(name: '러닝', interestSlug: 'running', region: '서울'),
      ),
    ).called(1);
  });

  test('update 도 규칙을 본 뒤 cover_path 를 넘긴다', () async {
    when(
      () => groups.update(any(), any(), coverPath: any(named: 'coverPath')),
    ).thenAnswer((_) async => const Ok(null));

    await useCase.update(
      'g1',
      const GroupDraft(name: '러닝', interestSlug: 'running', region: '서울'),
      coverPath: 'g1/cover.webp',
    );

    verify(
      () => groups.update(
        'g1',
        const GroupDraft(name: '러닝', interestSlug: 'running', region: '서울'),
        coverPath: 'g1/cover.webp',
      ),
    ).called(1);
  });

  group('대표사진', () {
    setUp(() => when(() => groups.removeCover(any())).thenAnswer((_) async {}));

    test('만들기에 사진이 있으면 만든 뒤 올리고 그 경로로 고친다', () async {
      when(() => groups.create(any())).thenAnswer((_) async => const Ok('g1'));
      stubUpload();
      stubUpdate();
      final image = testImage();

      final created = valueOf(await useCase.create(draft, cover: image));

      expect(created, const CreatedGroup(groupId: 'g1'));
      verifyInOrder([
        () => groups.create(draft),
        () => groups.uploadCover('g1', image),
        () => groups.update('g1', draft, coverPath: 'g1/new.webp'),
      ]);
      verifyNever(() => groups.removeCover(any()));
    });

    test('만들기의 사진 올리기가 실패해도 모닥은 남기고 coverFailure 로 알린다', () async {
      when(() => groups.create(any())).thenAnswer((_) async => const Ok('g1'));
      stubUpload(const Err(Failure.network()));

      final created = valueOf(await useCase.create(draft, cover: testImage()));

      expect(created.groupId, 'g1');
      expect(
        created.coverFailure?.failureCode,
        FailureCode.groupCoverUploadFailed,
      );
      verifyNever(
        () => groups.update(any(), any(), coverPath: any(named: 'coverPath')),
      );
    });

    test('만든 뒤 고치기가 실패하면 올린 파일을 지운다', () async {
      when(() => groups.create(any())).thenAnswer((_) async => const Ok('g1'));
      stubUpload();
      stubUpdate(const Err(Failure.network()));

      final created = valueOf(await useCase.create(draft, cover: testImage()));

      expect(created.coverFailure, isNotNull);
      verify(() => groups.removeCover('g1/new.webp')).called(1);
    });

    test('바꾸기는 올린 경로로 고치고 성공하면 이전 파일을 지운다', () async {
      stubUpload();
      stubUpdate();

      final result = await useCase.update(
        'g1',
        draft,
        coverPath: 'g1/old.webp',
        cover: CoverChange.replace(testImage()),
      );

      expect(result, isA<Ok<void>>());
      verify(
        () => groups.update('g1', draft, coverPath: 'g1/new.webp'),
      ).called(1);
      verify(() => groups.removeCover('g1/old.webp')).called(1);
    });

    test('바꾸기의 올리기가 실패하면 고치지 않고 groupCoverUploadFailed', () async {
      stubUpload(const Err(Failure.network()));

      final result = await useCase.update(
        'g1',
        draft,
        coverPath: 'g1/old.webp',
        cover: CoverChange.replace(testImage()),
      );

      expect(codeOf(result), FailureCode.groupCoverUploadFailed);
      verifyNever(
        () => groups.update(any(), any(), coverPath: any(named: 'coverPath')),
      );
      verifyNever(() => groups.removeCover(any()));
    });

    test('바꾸기의 고치기가 실패하면 새 파일을 지우고 이전 파일은 둔다', () async {
      stubUpload();
      stubUpdate(const Err(Failure.network()));

      await useCase.update(
        'g1',
        draft,
        coverPath: 'g1/old.webp',
        cover: CoverChange.replace(testImage()),
      );

      verify(() => groups.removeCover('g1/new.webp')).called(1);
      verifyNever(() => groups.removeCover('g1/old.webp'));
    });

    test('지우기는 경로를 null 로 고치고 이전 파일을 지운다', () async {
      stubUpdate();

      await useCase.update(
        'g1',
        draft,
        coverPath: 'g1/old.webp',
        cover: const CoverChange.remove(),
      );

      verify(() => groups.update('g1', draft, coverPath: null)).called(1);
      verify(() => groups.removeCover('g1/old.webp')).called(1);
    });

    test('규칙에 어긋나면 사진도 올리지 않는다', () async {
      final result = await useCase.update(
        'g1',
        const GroupDraft(name: 'a', interestSlug: 'running', region: '서울'),
        coverPath: null,
        cover: CoverChange.replace(testImage()),
      );

      expect(codeOf(result), FailureCode.groupNameLength);
      verifyNever(() => groups.uploadCover(any(), any()));
    });
  });

  test('search 는 한 페이지 20개', () async {
    when(
      () => groups.search(
        any(),
        cursor: any(named: 'cursor'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const Ok(CursorPage(items: [])));

    await useCase.search(const GroupSearchQuery(), cursor: 'c');

    verify(
      () => groups.search(const GroupSearchQuery(), cursor: 'c', limit: 20),
    ).called(1);
  });
}
