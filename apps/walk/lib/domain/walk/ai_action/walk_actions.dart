import 'package:injectable/injectable.dart';

import '../../ai_action/ai_action.dart';
import '../../chat/chat_model.dart';
import '../../settings/repository/settings_repository.dart';
import '../entity/step_goal.dart';

/// 걷기 AI 모드 도구 — 하루 걸음 목표(스펙 2026-12-18 §4). 걸음 수 읽기는 기록 도구 `daily_steps`.
@lazySingleton
class WalkActions extends AiActionGroup {
  WalkActions(this._settings);

  final SettingsRepository _settings;

  @override
  String get rule =>
      '걷기: 하루 걸음 목표를 바꾸라고 하면 walk_set_goal(${StepGoal.min}~${StepGoal.max}보, '
      '${StepGoal.step}보 단위로 맞춘다).';

  @override
  late final List<AiAction> actions = [_SetGoal(this)];

  static const setGoalName = 'walk_set_goal';
}

class _SetGoal extends AiAction {
  const _SetGoal(this._g);

  final WalkActions _g;

  @override
  String get name => WalkActions.setGoalName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: WalkActions.setGoalName,
    description:
        '하루 걸음 목표를 바꾼다. ${StepGoal.min}~${StepGoal.max} 사이, ${StepGoal.step}보 단위로 '
        '맞춰 저장한다. 바로 저장한다.',
    parameters: {
      'type': 'object',
      'properties': {
        'steps': {'type': 'integer', 'description': '새 하루 목표 걸음 수'},
      },
      'required': ['steps'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final raw = input['steps'];
    final steps = switch (raw) {
      final int n => n,
      final double d when d.isFinite => d.round(),
      _ => null,
    };
    if (steps == null || steps <= 0) {
      return const AiActionOutcome.rejected('invalid_steps');
    }
    final before = _g._settings.load().stepGoal;
    final goal = StepGoal.clamp(steps);
    if (goal == before) return const AiActionOutcome.rejected('no_change');
    await _g._settings.save(_g._settings.load().copyWith(stepGoal: goal));
    return AiActionOutcome.done(
      {'step_goal': goal, if (goal != steps) 'adjusted_from': steps},
      receipt: AiActionReceipt(
        area: AiActionArea.walk,
        verb: AiActionVerb.updated,
        title: '$before → $goal',
        undo: () async {
          // 그사이 사람이 다시 바꿨으면 덮지 않는다.
          if (_g._settings.load().stepGoal != goal) return false;
          await _g._settings.save(
            _g._settings.load().copyWith(stepGoal: before),
          );
          return true;
        },
      ),
    );
  }
}
