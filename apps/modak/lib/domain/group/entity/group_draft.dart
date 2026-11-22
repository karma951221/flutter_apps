import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_draft.freezed.dart';

/// 모닥 만들기 · 고치기 입력. 검증은 `GroupInputPolicy`.
@freezed
class GroupDraft with _$GroupDraft {
  @override
  final String name;
  @override
  final String? description;
  @override
  final String interestSlug;
  @override
  final String region;
  @override
  final int memberLimit;

  const GroupDraft({
    required this.name,
    this.description,
    required this.interestSlug,
    required this.region,
    this.memberLimit = defaultMemberLimit,
  });

  /// 정원 기본값(groups 결정 1).
  static const defaultMemberLimit = 30;
}
