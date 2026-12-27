import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/settings/entity/app_settings.dart';
import '../../../domain/settings/repository/settings_repository.dart';

/// 앱 색(primary 프리셋). `ThemeCubit` 과 같이 `MaterialApp` 위에 둔다. 처음 값은 동기 load 라
/// 첫 프레임부터 저장된 색으로 뜬다.
class AppPaletteCubit extends Cubit<AppPalette> {
  AppPaletteCubit(this._repository) : super(_repository.load().palette);

  final SettingsRepository _repository;

  /// 즉시 반영하고 저장한다.
  Future<void> select(AppPalette palette) async {
    if (palette == state) return;
    emit(palette);
    await _repository.save(_repository.load().copyWith(palette: palette));
  }
}
