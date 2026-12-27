import 'package:injectable/injectable.dart';

import '../chat/chat_model.dart';
import '../settings/entity/app_settings.dart';
import '../settings/repository/settings_repository.dart';
import 'ai_action.dart';
import 'ai_screen.dart';

/// 앱 전체 AI 모드 도구 — 화면 열기 · 앱 설정(스펙 2026-12-18 §4 "화면" · "설정" 줄).
///
/// 직접 조작할 도구가 없는 일(위치 기록 켜기처럼 권한 창이 필요한 것, 키 · 잠금 · 백업 복원처럼 도구로 열지
/// 않는 것)은 `screen_open` 으로 그 화면을 열어 사람이 하게 한다.
@lazySingleton
class AppActions extends AiActionGroup {
  AppActions(this._screens, this._settings);

  final AiScreenRequests _screens;
  final SettingsRepository _settings;

  @override
  String get rule =>
      '화면 · 설정: 사용자가 어떤 화면을 보여 달라 · 열어 달라고 하거나, 도구로 할 수 없는 일(위치 기록 켜기 · '
      '권한 · API 키 · 일기 잠금 · 백업 복원 · 알림 설정 같은 기능 설정)이면 screen_open 으로 그 화면을 열고 '
      '거기서 하라고 짧게 안내한다. 화면 테마(밝게 · 어둡게 · 시스템)는 settings_update.';

  @override
  late final List<AiAction> actions = [
    _ScreenOpen(this),
    _SettingsUpdate(this),
  ];

  static const screenOpenName = 'screen_open';
  static const settingsUpdateName = 'settings_update';
}

class _ScreenOpen extends AiAction {
  const _ScreenOpen(this._g);

  final AppActions _g;

  @override
  String get name => AppActions.screenOpenName;

  @override
  bool get readOnly => true;

  @override
  ToolSpec get spec => ToolSpec(
    name: AppActions.screenOpenName,
    description:
        '앱 화면을 연다. 탭(alarm · schedule · weather · gift(주고받기) · diary · map · walk · chat · settings)이나 '
        '기능 설정(alarmSettings · scheduleSettings · diarySettings · walkSettings · mapSettings(위치 '
        '기록 · 권한) · chatSettings(API 키 · 동의) · backup). 바꾸지는 않는다.',
    parameters: {
      'type': 'object',
      'properties': {
        'screen': {
          'type': 'string',
          'enum': [for (final s in AiScreen.values) s.name],
        },
      },
      'required': ['screen'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final name = input['screen'];
    final screen = name is String ? AiScreen.values.asNameMap()[name] : null;
    if (screen == null) return const AiActionOutcome.rejected('invalid_screen');
    if (!_g._screens.open(screen)) {
      return const AiActionOutcome.rejected('screen_unavailable');
    }
    return AiActionOutcome.done({'opened': screen.name});
  }
}

class _SettingsUpdate extends AiAction {
  const _SettingsUpdate(this._g);

  final AppActions _g;

  @override
  String get name => AppActions.settingsUpdateName;

  @override
  ToolSpec get spec => ToolSpec(
    name: AppActions.settingsUpdateName,
    description: '앱 설정을 바꾼다. 지금은 화면 테마만. 바로 저장한다.',
    parameters: {
      'type': 'object',
      'properties': {
        'theme': {
          'type': 'string',
          'enum': [for (final m in AppThemeMode.values) m.name],
          'description': 'system(폰 설정을 따름) · light(밝게) · dark(어둡게)',
        },
      },
      'required': ['theme'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final name = input['theme'];
    final mode = name is String ? AppThemeMode.values.asNameMap()[name] : null;
    if (mode == null) return const AiActionOutcome.rejected('invalid_theme');
    final before = _g._settings.load().themeMode;
    if (before == mode) return const AiActionOutcome.rejected('no_change');
    await _g._settings.save(_g._settings.load().copyWith(themeMode: mode));
    return AiActionOutcome.done(
      {'theme': mode.name},
      receipt: AiActionReceipt(
        area: AiActionArea.settings,
        verb: AiActionVerb.updated,
        // 카드가 테마 이름으로 바꿔 보인다.
        title: mode.name,
        undo: () async {
          if (_g._settings.load().themeMode != mode) return false;
          await _g._settings.save(
            _g._settings.load().copyWith(themeMode: before),
          );
          return true;
        },
      ),
    );
  }
}
