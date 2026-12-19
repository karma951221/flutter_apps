import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/settings/entity/app_settings.dart';
import 'package:walk/domain/settings/repository/settings_repository.dart';
import 'package:walk/domain/walk/ai_action/walk_actions.dart';

class _MemorySettings implements SettingsRepository {
  AppSettings value = const AppSettings(stepGoal: 8000);

  @override
  AppSettings load() => value;

  @override
  Future<void> save(AppSettings settings) async => value = settings;
}

void main() {
  late _MemorySettings settings;
  late WalkActions actions;

  setUp(() {
    settings = _MemorySettings();
    actions = WalkActions(settings);
  });

  Future<AiActionOutcome> run(Map<String, Object?> input) =>
      actions.actions.single.perform(input);

  test('목표를 천 보 단위로 맞춰 저장하고, 되돌리면 원래대로', () async {
    final out = await run({'steps': 12345});
    final done = out as AiActionDone;
    expect(settings.value.stepGoal, 12000);
    expect(done.echo['adjusted_from'], 12345);
    expect(done.receipt!.title, '8000 → 12000');

    expect(await done.receipt!.undo!(), isTrue);
    expect(settings.value.stepGoal, 8000);
  });

  test('범위 밖은 끝으로 맞추고, 같으면 no_change · 틀리면 invalid_steps', () async {
    await run({'steps': 99999});
    expect(settings.value.stepGoal, 30000);
    expect(
      await run({'steps': 30000}),
      const AiActionOutcome.rejected('no_change'),
    );
    expect(
      await run({'steps': '많이'}),
      const AiActionOutcome.rejected('invalid_steps'),
    );
  });

  test('그사이 사람이 바꿨으면 되돌리지 않는다', () async {
    final receipt = ((await run({'steps': 10000})) as AiActionDone).receipt!;
    settings.value = settings.value.copyWith(stepGoal: 5000);
    expect(await receipt.undo!(), isFalse);
    expect(settings.value.stepGoal, 5000);
  });
}
