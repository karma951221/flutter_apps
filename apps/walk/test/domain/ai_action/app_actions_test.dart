import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_action/ai_action.dart';
import 'package:walk/domain/ai_action/ai_screen.dart';
import 'package:walk/domain/ai_action/app_actions.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/settings/entity/app_settings.dart';
import 'package:walk/domain/settings/repository/settings_repository.dart';

class _MemorySettings implements SettingsRepository {
  AppSettings value = const AppSettings(themeMode: AppThemeMode.system);

  @override
  AppSettings load() => value;

  @override
  Future<void> save(AppSettings settings) async => value = settings;
}

void main() {
  late AiScreenRequests screens;
  late _MemorySettings settings;
  late AppActions actions;

  setUp(() {
    screens = AiScreenRequests();
    settings = _MemorySettings();
    actions = AppActions(screens, settings);
  });

  Future<AiActionOutcome> run(String name, Map<String, Object?> input) =>
      actions.actions.firstWhere((a) => a.name == name).perform(input);

  test('도구 이름은 screen_ · settings_ 접두사', () {
    expect(actions.actions.map((a) => a.name), [
      'screen_open',
      'settings_update',
    ]);
    for (final a in actions.actions) {
      expect(chatToolKindOf(a.name), ChatToolKind.appAction);
    }
  });

  test('screen_open 은 듣는 셸에 화면을 알리고 카드 없이 끝난다', () async {
    final opened = <AiScreen>[];
    screens.requests.listen(opened.add);

    final out = await run('screen_open', {'screen': 'mapSettings'});
    await pumpEventQueue();

    expect(opened, [AiScreen.mapSettings]);
    expect((out as AiActionDone).receipt, isNull);
    expect(
      await run('screen_open', {'screen': 'nowhere'}),
      const AiActionOutcome.rejected('invalid_screen'),
    );
  });

  test('듣는 셸이 없으면 screen_unavailable', () async {
    expect(
      await run('screen_open', {'screen': 'alarm'}),
      const AiActionOutcome.rejected('screen_unavailable'),
    );
  });

  test('settings_update 는 테마를 저장하고, 되돌리면 원래대로', () async {
    final receipt =
        ((await run('settings_update', {'theme': 'dark'})) as AiActionDone)
            .receipt!;
    expect(settings.value.themeMode, AppThemeMode.dark);
    expect(receipt.area, AiActionArea.settings);
    expect(receipt.title, 'dark');

    expect(await receipt.undo!(), isTrue);
    expect(settings.value.themeMode, AppThemeMode.system);
    expect(
      await run('settings_update', {'theme': 'system'}),
      const AiActionOutcome.rejected('no_change'),
    );
  });
}
