import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/domain/group/entity/group_draft.dart';
import 'package:modak/domain/group/policy/group_input_policy.dart';

import '../../../support/fakes.dart';

GroupDraft _draft({
  String name = '마포 러닝',
  String? description,
  String interestSlug = 'running',
  String region = '서울 마포구',
  int memberLimit = 30,
}) => GroupDraft(
  name: name,
  description: description,
  interestSlug: interestSlug,
  region: region,
  memberLimit: memberLimit,
);

void main() {
  test('앞뒤 공백을 지우고 빈 소개는 null', () {
    final draft = valueOf(
      GroupInputPolicy.normalize(
        _draft(name: '  마포 러닝 ', description: '   ', region: ' 서울 마포구 '),
      ),
    );

    expect(draft, _draft());
  });

  test('정원 기본값은 30', () {
    expect(
      const GroupDraft(name: 'ab', interestSlug: 'x', region: 'y').memberLimit,
      30,
    );
  });

  group('이름', () {
    test('2자 · 30자는 된다', () {
      expect(codeOf(GroupInputPolicy.normalize(_draft(name: 'ab'))), isNull);
      expect(
        codeOf(GroupInputPolicy.normalize(_draft(name: 'a' * 30))),
        isNull,
      );
    });

    test('1자 · 31자 · 공백만은 groupNameLength', () {
      for (final name in ['a', 'a' * 31, '   ']) {
        expect(
          codeOf(GroupInputPolicy.normalize(_draft(name: name))),
          FailureCode.groupNameLength,
          reason: name,
        );
      }
    });
  });

  test('소개 501자는 groupDescriptionTooLong', () {
    expect(
      codeOf(GroupInputPolicy.normalize(_draft(description: 'a' * 501))),
      FailureCode.groupDescriptionTooLong,
    );
  });

  test('관심사가 비면 groupInterestRequired', () {
    expect(
      codeOf(GroupInputPolicy.normalize(_draft(interestSlug: ' '))),
      FailureCode.groupInterestRequired,
    );
  });

  test('동네가 비거나 31자면 groupRegionLength', () {
    for (final region in ['', '가' * 31]) {
      expect(
        codeOf(GroupInputPolicy.normalize(_draft(region: region))),
        FailureCode.groupRegionLength,
      );
    }
  });

  test('정원은 3~100', () {
    expect(codeOf(GroupInputPolicy.normalize(_draft(memberLimit: 3))), isNull);
    expect(
      codeOf(GroupInputPolicy.normalize(_draft(memberLimit: 100))),
      isNull,
    );
    for (final limit in [2, 101]) {
      expect(
        codeOf(GroupInputPolicy.normalize(_draft(memberLimit: limit))),
        FailureCode.groupMemberLimitInvalid,
      );
    }
  });
}
