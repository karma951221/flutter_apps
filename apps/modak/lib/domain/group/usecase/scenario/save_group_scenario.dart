import 'package:core/core.dart';

import '../../entity/group_draft.dart';
import '../../policy/group_input_policy.dart';
import '../../repository/group_repository.dart';

/// 모닥 만들기 · 고치기 — [GroupInputPolicy] 로 다듬은 뒤 저장한다. 규칙에 어긋나면
/// 서버에 묻지 않는다.
class SaveGroupScenario {
  const SaveGroupScenario(this._groups);

  final GroupRepository _groups;

  Future<Result<String>> create(GroupDraft draft) async =>
      switch (GroupInputPolicy.normalize(draft)) {
        Ok(:final value) => await _groups.create(value),
        Err(:final failure) => Err(failure),
      };

  Future<Result<void>> update(
    String groupId,
    GroupDraft draft, {
    required String? coverPath,
  }) async => switch (GroupInputPolicy.normalize(draft)) {
    Ok(:final value) => await _groups.update(
      groupId,
      value,
      coverPath: coverPath,
    ),
    Err(:final failure) => Err(failure),
  };
}
