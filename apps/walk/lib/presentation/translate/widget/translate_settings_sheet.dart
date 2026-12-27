import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translate_language.dart';
import '../../../domain/translate/translate_photo_store.dart';
import '../../../domain/translate/translate_settings.dart';
import '../../common/format_bytes.dart';

/// 번역 설정 시트 — 대상 언어 · 정확하게 · 읽는 법 · 데이터 절약(설계 §4). 바꾸면 바로 저장한다.
Future<void> showTranslateSettingsSheet(BuildContext context) => showAppSheet(
  context: context,
  builder: (_) => const _TranslateSettingsSheet(),
);

/// 대상 언어만 고르는 시트(새 번역 시트의 언어 줄).
Future<void> showTranslateLanguageSheet(BuildContext context) => showAppSheet(
  context: context,
  builder: (_) => const _TranslateSettingsSheet(languageOnly: true),
);

class _TranslateSettingsSheet extends StatefulWidget {
  const _TranslateSettingsSheet({this.languageOnly = false});

  final bool languageOnly;

  @override
  State<_TranslateSettingsSheet> createState() =>
      _TranslateSettingsSheetState();
}

class _TranslateSettingsSheetState extends State<_TranslateSettingsSheet> {
  final _settings = getIt<TranslateSettings>();

  /// 번역 사진이 차지하는 크기(설계 §7 — 설정에 용량 표시).
  late final Future<int> _photoBytes = getIt<TranslatePhotoStore>()
      .totalBytes()
      .catchError((Object _) => 0);

  Future<void> _set(Future<void> Function() write) async {
    await write();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languages = [
      for (final l in TranslateLanguage.values)
        AppSelectTile(
          key: ValueKey('translate-lang-${l.code}'),
          title: Text(l.nativeName),
          selected: _settings.target == l,
          onTap: () async {
            await _set(() => _settings.setTarget(l));
            if (widget.languageOnly && context.mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
    ];
    if (widget.languageOnly) {
      return AppSheetScaffold.draggable(
        title: l10n.walkTranslateSettingTarget,
        children: languages,
      );
    }
    return AppSheetScaffold.draggable(
      title: l10n.walkTranslateSettings,
      initialSize: 0.75,
      children: [
        AppSectionHeader(l10n.walkTranslateSettingHow),
        AppSwitchTile(
          title: Text(l10n.walkTranslateSettingAccurate),
          subtitle: Text(l10n.walkTranslateSettingAccurateHint),
          value: _settings.accurate,
          onChanged: (on) => _set(() => _settings.setAccurate(on)),
        ),
        AppSwitchTile(
          title: Text(l10n.walkTranslateSettingReading),
          value: _settings.reading,
          onChanged: (on) => _set(() => _settings.setReading(on)),
        ),
        AppSwitchTile(
          title: Text(l10n.walkTranslateSettingDataSaver),
          subtitle: Text(l10n.walkTranslateSettingDataSaverHint),
          value: _settings.dataSaver,
          onChanged: (on) => _set(() => _settings.setDataSaver(on)),
        ),
        AppSectionHeader(l10n.walkTranslateSettingTarget),
        ...languages,
        FutureBuilder<int>(
          future: _photoBytes,
          builder: (context, snap) => snap.hasData
              ? AppFootnote(
                  l10n.walkTranslateStorage(formatBytes(snap.data!)),
                  key: const Key('translate-storage'),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
