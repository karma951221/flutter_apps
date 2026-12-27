import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/settings/prefs_settings_repository.dart';
import 'package:walk/domain/settings/entity/app_settings.dart';
import 'package:walk/presentation/settings/cubit/app_palette_cubit.dart';
import 'package:walk/presentation/settings/cubit/theme_cubit.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  AppPaletteCubit build() {
    final cubit = AppPaletteCubit(PrefsSettingsRepository(prefs));
    addTearDown(cubit.close);
    return cubit;
  }

  test('기본은 초록', () => expect(build().state, AppPalette.green));

  test('고르면 바로 바뀌고, 다시 켜도 그 색이다', () async {
    final cubit = build();
    final saved = cubit.select(AppPalette.violet);
    expect(cubit.state, AppPalette.violet);
    await saved;
    expect(prefs.getString(PrefsSettingsRepository.paletteKey), 'violet');
    expect(build().state, AppPalette.violet);
  });

  test('모르는 값 · 문자열이 아닌 값이면 초록', () async {
    for (final Object broken in ['sepia', 3]) {
      SharedPreferences.setMockInitialValues({
        PrefsSettingsRepository.paletteKey: broken,
      });
      prefs = await SharedPreferences.getInstance();
      expect(build().state, AppPalette.green);
    }
  });

  test('색과 라이트 · 다크를 이어 바꿔도 서로 지우지 않는다', () async {
    final repo = PrefsSettingsRepository(prefs);
    final theme = ThemeCubit(repo);
    addTearDown(theme.close);
    await Future.wait([
      build().select(AppPalette.orange),
      theme.select(AppThemeMode.dark),
    ]);
    expect(repo.load().palette, AppPalette.orange);
    expect(repo.load().themeMode, AppThemeMode.dark);
  });
}
