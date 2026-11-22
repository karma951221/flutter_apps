import 'package:core/core.dart';

import '../../entity/event_draft.dart';
import '../../policy/event_input_policy.dart';
import '../../repository/event_repository.dart';

/// 불 지피기 — [EventInputPolicy] 로 다듬은 뒤 만든다. 규칙에 어긋나면 서버에 묻지 않는다.
class CreateEventScenario {
  const CreateEventScenario(this._events, this._policy);

  final EventRepository _events;
  final EventInputPolicy _policy;

  Future<Result<String>> call(String groupId, EventDraft draft) async =>
      switch (_policy.normalize(draft)) {
        Ok(:final value) => await _events.create(groupId, value),
        Err(:final failure) => Err(failure),
      };
}
