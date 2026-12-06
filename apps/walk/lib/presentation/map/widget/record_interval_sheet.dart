import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/location/entity/record_interval.dart';
import '../../../domain/location/recorder/recorder_status.dart';
import '../cubit/map_record_cubit.dart';
import 'enable_location_record.dart';
import 'record_interval_custom_dialog.dart';

/// 주기 이름 — "평소" · "5초마다" · "1분마다" · "2분 30초마다".
String recordIntervalLabel(AppLocalizations l10n, RecordInterval interval) =>
    switch (interval) {
      RecordIntervalNormal() => l10n.walkRecordIntervalNormal,
      RecordIntervalFixed(:final seconds) => recordSecondsLabel(l10n, seconds),
    };

/// 고정 주기 [seconds] 초의 이름 — 1분 미만은 초, 딱 떨어지면 분, 아니면 분 + 초.
String recordSecondsLabel(AppLocalizations l10n, int seconds) =>
    switch (seconds) {
      < 60 => l10n.walkRecordIntervalSeconds(seconds),
      final s when s % 60 == 0 => l10n.walkRecordIntervalMinutes(s ~/ 60),
      final s => l10n.walkRecordIntervalMinutesSeconds(s ~/ 60, s % 60),
    };

String _detail(AppLocalizations l10n, RecordInterval interval) =>
    switch (interval) {
      RecordIntervalNormal() => l10n.walkRecordIntervalNormalDetail,
      _ when interval.isDetailed => l10n.walkRecordIntervalShortDetail,
      _ => l10n.walkRecordIntervalLongDetail,
    };

/// 시트 행 키 — `record-interval-normal` · `record-interval-30`(초).
Key _tileKey(RecordInterval interval) =>
    Key('record-interval-${interval.fixedSeconds ?? 'normal'}');

/// 기록 주기를 고르는 시트 — 지도의 기록 버튼과 지도 설정의 기록 주기 행이 연다.
///
/// 평소 + 자주 쓰는 고정 주기([RecordInterval.presets])를 빠른 선택으로, 그 밖은 "직접 정하기"로
/// 초를 적는다. 지금 주기가 프리셋이 아니면 그 주기도 고른 행으로 보인다. 고르면
/// [MapRecordCubit.setInterval] 을 부르고 닫는다. 떠 있는 동안 바뀐 상태를 따르고, 기록이 꺼져
/// 있거나 바꾸는 중이면 고를 수 없다.
///
/// 기록 중이면 맨 아래 "기록 끄기" 행이 있다 — 누르면 시트를 닫고 확인 없이
/// [disableLocationRecord] 로 멈춘다(다시 켜기 쉬워서). 실패 스낵바는 시트를 연 화면에 뜬다.
Future<void> showRecordIntervalSheet(BuildContext context) async {
  final cubit = context.read<MapRecordCubit>();
  final turnOff = await showAppSheet<bool>(
    context: context,
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const _RecordIntervalSheet()),
  );
  if (turnOff != true || !context.mounted) return;
  await disableLocationRecord(context, cubit);
}

class _RecordIntervalSheet extends StatelessWidget {
  const _RecordIntervalSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<MapRecordCubit>();
    final state = context.watch<MapRecordCubit>().state;
    final current = recordIntervalOf(state.status);
    final enabled = current != null && !state.busy;

    void choose(RecordInterval interval) {
      if (interval != current) unawaited(cubit.setInterval(interval));
      Navigator.pop(context);
    }

    Future<void> custom() async {
      final seconds = await showRecordIntervalCustomDialog(
        context,
        initialSeconds: current?.fixedSeconds,
      );
      if (seconds == null || !context.mounted) return;
      choose(RecordInterval.fixed(seconds));
    }

    final choices = [
      const RecordInterval.normal(),
      ...RecordInterval.presets,
      if (current is RecordIntervalFixed &&
          !RecordInterval.presets.contains(current))
        current,
    ];
    return AppSheetScaffold(
      title: l10n.walkRecordInterval,
      description: l10n.walkRecordIntervalHint,
      children: [
        for (final interval in choices)
          AppSelectTile(
            key: _tileKey(interval),
            title: Text(recordIntervalLabel(l10n, interval)),
            subtitle: Text(_detail(l10n, interval)),
            enabled: enabled,
            selected: interval == current,
            onTap: enabled ? () => choose(interval) : null,
          ),
        // 고르는 행이 아니라 입력을 여는 행이라 체크 대신 연필.
        AppListTile(
          key: const Key('record-interval-custom'),
          title: Text(l10n.walkRecordIntervalCustom),
          subtitle: Text(l10n.walkRecordIntervalCustomDetail),
          enabled: enabled,
          trailing: const Icon(Icons.edit_outlined),
          onTap: enabled ? () => unawaited(custom()) : null,
        ),
        // 알림의 끄기 버튼까지 가지 않고 지도에서 바로 멈춘다. 지도를 가리는 버튼은 늘리지 않는다.
        if (state.status is RecorderRunning)
          AppListTile(
            key: const Key('record-interval-off'),
            title: Text(l10n.walkRecordOff),
            subtitle: Text(l10n.walkRecordOffDetail),
            enabled: !state.busy,
            trailing: const Icon(Icons.location_off_outlined),
            onTap: state.busy ? null : () => Navigator.pop(context, true),
          ),
      ],
    );
  }
}
