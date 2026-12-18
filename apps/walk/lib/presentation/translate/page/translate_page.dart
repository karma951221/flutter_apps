import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/chat_settings.dart';
import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/translate/translate_settings.dart';
import '../../../domain/translate/translation.dart';
import '../../../domain/translate/translation_repository.dart';
import '../../../domain/translate/translator.dart';
import '../../settings/open_settings.dart';
import '../translate_flow.dart';
import '../widget/translate_settings_sheet.dart';
import '../widget/translation_history_tile.dart';

/// 도구 탭 › 번역(D6) — [사진 찍기] · [앨범에서] · 대상 언어 칩, 그 아래 최근 번역.
///
/// 키가 없으면 버튼 대신 키 안내(물어보기 설정으로). 보일 때마다([active]) 키 · 연결을 다시 본다.
class TranslatePage extends StatefulWidget {
  const TranslatePage({required this.active, super.key});

  final bool active;

  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  final _translator = getIt<Translator>();
  final _settings = getIt<TranslateSettings>();
  late final Stream<List<Translation>> _all = getIt<TranslationRepository>()
      .watchAll();

  TranslateAvailability? _availability;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  @override
  void didUpdateWidget(TranslatePage old) {
    super.didUpdateWidget(old);
    if (!old.active && widget.active) unawaited(_check());
  }

  Future<void> _check() async {
    final a = await _translator.availability();
    if (mounted) setState(() => _availability = a);
  }

  Future<void> _start({required bool camera}) async {
    await startTranslate(context, camera: camera);
    await _check();
  }

  Future<void> _pickLanguage() async {
    await showTranslateLanguageSheet(context);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final availability = _availability;
    // 앱바는 도구 탭이 그린다.
    return Scaffold(
      body: switch (availability) {
        null => const AppLoading(delayed: true),
        TranslateNoKey() => AppPlaceholder(
          icon: Icons.key_outlined,
          message: l10n.walkTranslateNoKey,
          actionLabel: settingsOpener(context, SettingsTarget.chat) == null
              ? null
              : l10n.walkTranslateOpenChatSettings,
          onAction: settingsOpener(context, SettingsTarget.chat),
        ),
        _ => StreamBuilder<List<Translation>>(
          stream: _all,
          builder: (context, snap) => _content(context, snap.data),
        ),
      },
    );
  }

  Widget _content(BuildContext context, List<Translation>? all) {
    final l10n = AppLocalizations.of(context);
    final gpt = getIt<ChatSettings>().connectedVendor == ChatVendor.openai;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: AppButton.primary(
                  key: const Key('translate-camera'),
                  label: l10n.walkTranslateTakePhoto,
                  onPressed: () => _start(camera: true),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton.secondary(
                  key: const Key('translate-gallery'),
                  label: l10n.walkTranslatePickPhoto,
                  onPressed: () => _start(camera: false),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ActionChip(
              key: const Key('translate-target'),
              avatar: const Icon(Icons.translate),
              label: Text(
                l10n.walkTranslateTarget(_settings.target.nativeName),
              ),
              onPressed: _pickLanguage,
            ),
          ),
        ),
        if (gpt) AppFootnote(l10n.walkTranslateGptUnverified),
        // 기록을 읽기 전(로컬이라 바로 온다)에는 비워 둔다 — 목록 안의 AppLoading 은 높이가 무한이다.
        if (all == null)
          const SizedBox.shrink()
        else if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: AppPlaceholder(
              icon: Icons.restaurant_menu_outlined,
              message: l10n.walkTranslateEmpty,
            ),
          )
        else ...[
          AppSectionHeader(l10n.walkTranslateRecent),
          for (final t in all) TranslationHistoryTile(translation: t),
          AppFootnote(l10n.walkTranslateHistoryHint),
        ],
      ],
    );
  }
}
