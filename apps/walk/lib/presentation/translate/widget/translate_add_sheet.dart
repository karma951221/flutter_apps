import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/chat_settings.dart';
import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/translate/translate_settings.dart';
import '../../../domain/translate/translator.dart';
import '../translate_flow.dart';
import 'translate_settings_sheet.dart';

enum _Source { camera, gallery }

/// 새 번역 — 대상 언어와 [사진 찍기] · [앨범에서]를 고르는 시트를 띄우고, 고른 대로 번역을 시작한다.
/// 키가 없으면 시트 대신 연결하라고 알린다.
Future<void> addTranslation(BuildContext context) async {
  final availability = await getIt<Translator>().availability();
  if (!context.mounted) return;
  if (availability is TranslateNoKey) {
    AppSnackBar.info(
      context,
      message: AppLocalizations.of(context).walkTranslateNoKey,
    );
    return;
  }
  final source = await showAppSheet<_Source>(
    context: context,
    builder: (_) => const _TranslateAddSheet(),
  );
  if (source == null || !context.mounted) return;
  await startTranslate(context, camera: source == _Source.camera);
}

/// 새 번역 ＋. 다른 탭의 ＋ 처럼 셸 `Scaffold` 에 둔다 — 스낵바가 뜨면 위로 비킨다.
class TranslateNewButton extends StatelessWidget {
  const TranslateNewButton({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    // 셸의 ＋ 는 탭마다 바뀐다 — 기본 Hero 태그가 겹치지 않게 끈다.
    heroTag: null,
    tooltip: AppLocalizations.of(context).walkTranslateNew,
    onPressed: () => unawaited(addTranslation(context)),
    child: const Icon(Icons.add),
  );
}

class _TranslateAddSheet extends StatefulWidget {
  const _TranslateAddSheet();

  @override
  State<_TranslateAddSheet> createState() => _TranslateAddSheetState();
}

class _TranslateAddSheetState extends State<_TranslateAddSheet> {
  final _settings = getIt<TranslateSettings>();

  Future<void> _pickLanguage() async {
    await showTranslateLanguageSheet(context);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetScaffold(
      title: l10n.walkTranslateNew,
      children: [
        AppListTile(
          key: const Key('translate-target'),
          leading: const Icon(Icons.translate),
          title: Text(l10n.walkTranslateSettingTarget),
          subtitle: Text(
            '${l10n.walkTranslateAutoDetect} → ${_settings.target.nativeName}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(_pickLanguage()),
        ),
        AppListTile(
          key: const Key('translate-camera'),
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(l10n.walkTranslateTakePhoto),
          onTap: () => Navigator.of(context).pop(_Source.camera),
        ),
        AppListTile(
          key: const Key('translate-gallery'),
          leading: const Icon(Icons.photo_library_outlined),
          title: Text(l10n.walkTranslatePickPhoto),
          onTap: () => Navigator.of(context).pop(_Source.gallery),
        ),
        if (getIt<ChatSettings>().connectedVendor == ChatVendor.openai)
          AppFootnote(l10n.walkTranslateGptUnverified),
      ],
    );
  }
}
