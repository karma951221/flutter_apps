import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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
  });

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
      'g1',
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
