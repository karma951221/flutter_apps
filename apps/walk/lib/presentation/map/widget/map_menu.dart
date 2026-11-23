import 'dart:async';

import 'package:flutter/material.dart' hide DayPeriod;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/location/entity/map_period.dart';
import '../../settings/open_settings.dart';
import '../../shell/widget/feature_menu.dart';
import '../cubit/map_record_cubit.dart';
import '../cubit/map_view_cubit.dart';
import '../cubit/map_view_state.dart';
import 'erase_location_days.dart';

/// 기록 탭 앱바 ⋮(지도일 때): 하루 보기에 기록이 있으면 '이 날의 위치 기록 지우기', 그 아래 지도 설정.
/// 잠긴 동안은 아무것도 없다.
class MapMenu extends StatelessWidget {
  const MapMenu({required this.unlocked, super.key});

  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = context.select<MapViewCubit, DateTime?>(
      (c) => _recordedDay(c.state),
    );
    return FeatureMenu(
      settings: SettingsTarget.map,
      showFeatureSettings: unlocked,
      entries: [
        if (day != null)
          FeatureMenuEntry(
            key: const Key('menu-map-erase-day'),
            label: l10n.walkMapEraseDay,
            icon: Icons.delete_outline,
            isDestructive: true,
            onTap: () => unawaited(_erase(context, day)),
          ),
      ],
    );
  }

  /// 하루 보기에 그려진 동선이 있는 날. 일기 핀만 있으면 지울 것이 없다.
  static DateTime? _recordedDay(MapViewState state) => switch (state) {
    MapViewReady(
      data: MapViewData(period: DayPeriod(:final date), :final track),
    )
        when !track.isEmpty =>
      date,
    _ => null,
  };

  static Future<void> _erase(BuildContext context, DateTime day) async {
    final view = context.read<MapViewCubit>();
    final record = context.read<MapRecordCubit>();
    if (!await eraseLocationDays(context, day, day)) return;
    if (!view.isClosed) unawaited(view.refresh());
    if (!record.isClosed) unawaited(record.load());
  }
}
