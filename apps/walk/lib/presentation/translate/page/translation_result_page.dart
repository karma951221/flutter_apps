import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translate_photo_store.dart';
import '../../../domain/translate/translation.dart';
import '../../../domain/translate/translation_repository.dart';
import '../../../domain/translate/translator.dart';
import '../format/translate_format.dart';
import '../translate_follow_up.dart';
import '../widget/translation_line_tile.dart';
import 'translation_show_page.dart';

/// 번역 결과(설계 §3 · §4) — 위에 사진, 아래 결과 줄(받는 대로 그린다).
///
/// 저장소를 본다 — 받는 일은 [Translator] 가 하므로 화면을 닫아도 끝까지 받는다. 항목을 누르면 고르고
/// (수량), [보여주기]로 직원에게 원문을 크게 보인다(D12). 길게 누르면 원문을 복사한다.
class TranslationResultPage extends StatefulWidget {
  const TranslationResultPage({required this.id, super.key});

  final String id;

  static Future<void> open(BuildContext context, String id) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => TranslationResultPage(id: id)),
      );

  @override
  State<TranslationResultPage> createState() => _TranslationResultPageState();
}

class _TranslationResultPageState extends State<TranslationResultPage> {
  final _repository = getIt<TranslationRepository>();
  final _translator = getIt<Translator>();
  late final Stream<Translation?> _stream = _repository.watch(widget.id);

  /// 고른 항목 — 줄 번호 → 수량.
  final _picked = <int, int>{};

  int get _pickedCount => _picked.values.fold(0, (a, b) => a + b);

  void _toggle(int index) => setState(() {
    if (_picked.remove(index) == null) _picked[index] = 1;
  });

  void _change(int index, int by) => setState(() {
    final next = (_picked[index] ?? 0) + by;
    if (next <= 0) {
      _picked.remove(index);
    } else {
      _picked[index] = next;
    }
  });

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    AppSnackBar.info(
      context,
      message: AppLocalizations.of(context).walkTranslateCopied,
    );
  }

  Future<void> _retry({bool? accurate}) async {
    setState(_picked.clear);
    await _translator.retry(widget.id, accurate: accurate);
  }

  Future<void> _delete(Translation t) async {
    final l10n = AppLocalizations.of(context);
    final messenger = Navigator.of(context).context;
    _translator.cancel(t.id);
    await _repository.delete(t.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    if (!messenger.mounted) return;
    // 사진은 스낵바가 닫힌 뒤 지운다 — 되돌리면 그대로 다시 쓴다.
    var undone = false;
    AppSnackBar.info(
      messenger,
      message: l10n.walkTranslateDeleted,
      actionLabel: l10n.walkTranslateUndo,
      onAction: () {
        undone = true;
        unawaited(_repository.restore(t));
      },
    );
    unawaited(
      Future<void>.delayed(const Duration(seconds: 8), () async {
        if (!undone) await getIt<TranslatePhotoStore>().delete(t.id);
      }),
    );
  }

  void _show(Translation t) {
    final picked = [
      for (final e in _picked.entries)
        if (e.key < t.lines.length) (line: t.lines[e.key], count: e.value),
    ];
    unawaited(TranslationShowPage.open(context, picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<Translation?>(
      stream: _stream,
      builder: (context, snap) {
        final t = snap.data;
        final streaming = t?.status == TranslationStatus.streaming;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.walkTranslateResultTitle),
            bottom: streaming
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(AppSpacing.xs),
                    child: LinearProgressIndicator(minHeight: AppSpacing.xs),
                  )
                : null,
            actions: [
              if (streaming)
                AppButton.text(
                  label: l10n.walkTranslateStop,
                  compact: true,
                  onPressed: () => _translator.cancel(widget.id),
                ),
              if (t != null && !streaming)
                AppOverflowMenu<VoidCallback>(
                  items: [
                    AppOverflowMenuItem(
                      value: _retry,
                      label: l10n.walkTranslateRetry,
                      icon: Icons.refresh,
                    ),
                    AppOverflowMenuItem(
                      value: () => _retry(accurate: true),
                      label: l10n.walkTranslateRetryAccurate,
                      icon: Icons.auto_awesome_outlined,
                    ),
                    AppOverflowMenuItem(
                      value: () => _delete(t),
                      label: l10n.walkTranslateDelete,
                      icon: Icons.delete_outline,
                      isDestructive: true,
                    ),
                  ],
                  onSelected: (run) => run(),
                ),
            ],
          ),
          body: switch (snap.connectionState) {
            ConnectionState.waiting when t == null => const AppLoading(
              delayed: true,
            ),
            _ when t == null => AppPlaceholder(
              icon: Icons.error_outline,
              message: l10n.walkTranslateFailed,
            ),
            _ => _body(context, t),
          },
          bottomNavigationBar: t == null ? null : _bottom(context, t),
        );
      },
    );
  }

  /// 아래 버튼 — 고른 항목이 있으면 [보여주기], 아니면 받은 결과가 있을 때 [이어서 묻기](이어 묻던 대화가
  /// 있으면 [대화 열기]).
  Widget? _bottom(BuildContext context, Translation t) {
    final l10n = AppLocalizations.of(context);
    final Widget button;
    if (_picked.isNotEmpty) {
      button = AppButton.primary(
        key: const Key('translate-show'),
        label: l10n.walkTranslateShow(_pickedCount),
        onPressed: () => _show(t),
      );
    } else if (t.status != TranslationStatus.streaming &&
        t.lines.any((l) => l is! TranslationSection)) {
      final conversation = t.conversationId;
      button = conversation == null
          ? AppButton.secondary(
              key: const Key('translate-follow-up'),
              label: l10n.walkTranslateFollowUp,
              onPressed: () => unawaited(startTranslateFollowUp(context, t)),
            )
          : AppButton.secondary(
              key: const Key('translate-open-conversation'),
              label: l10n.walkTranslateOpenConversation,
              onPressed: () => openTranslateConversation(conversation),
            );
    } else {
      return null;
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: button,
      ),
    );
  }

  Widget _body(BuildContext context, Translation t) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasLines = t.lines.isNotEmpty;
    final Widget? notice = switch (t.status) {
      TranslationStatus.partial => AppBanner(
        tone: AppBannerTone.warning,
        message: l10n.walkTranslatePartial,
        actionLabel: l10n.walkTranslateRetry,
        onAction: _retry,
      ),
      TranslationStatus.failed when hasLines => AppBanner(
        tone: AppBannerTone.error,
        message: l10n.walkTranslateFailed,
        actionLabel: l10n.walkTranslateRetry,
        onAction: _retry,
      ),
      _ => null,
    };
    final Widget? empty = hasLines
        ? null
        : switch (t.status) {
            TranslationStatus.streaming => AppPlaceholder(
              icon: Icons.translate,
              message: l10n.walkTranslateWorking,
            ),
            TranslationStatus.none => AppPlaceholder(
              icon: Icons.text_fields,
              message: l10n.walkTranslateNone,
              description: t.note.isEmpty ? null : t.note,
              actionLabel: l10n.walkTranslateRetry,
              onAction: _retry,
            ),
            TranslationStatus.same => AppPlaceholder(
              icon: Icons.check_circle_outline,
              message: l10n.walkTranslateSame(
                translateLanguageName(t.targetLang),
              ),
            ),
            _ => AppPlaceholder(
              icon: Icons.error_outline,
              message: l10n.walkTranslateFailed,
              actionLabel: l10n.walkTranslateRetry,
              onAction: _retry,
            ),
          };

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        _Photo(translation: t),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Text(
            translateHeadline(l10n, t),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ?notice,
        if (empty != null)
          Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: empty),
        for (var i = 0; i < t.lines.length; i++)
          switch (t.lines[i]) {
            TranslationSection(:final orig, :final tr) => AppSectionHeader(
              tr.isEmpty ? orig : '$tr · $orig',
            ),
            final TranslationItem item => TranslationItemTile(
              key: ValueKey('translate-line-$i'),
              item: item,
              count: _picked[i] ?? 0,
              onTap: () => _toggle(i),
              onLongPress: () => _copy(item.orig),
              onLess: () => _change(i, -1),
              onMore: () => _change(i, 1),
            ),
            final TranslationText text => TranslationTextTile(
              key: ValueKey('translate-line-$i'),
              text: text,
              onLongPress: () => _copy(text.orig),
            ),
          },
        if (t.items.isNotEmpty) AppFootnote(l10n.walkTranslateSelectHint),
      ],
    );
  }
}

/// 찍은 사진(영역 부분). 누르면 전체를 크게 본다.
class _Photo extends StatelessWidget {
  const _Photo({required this.translation});

  final Translation translation;

  static const _height = 180.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final file = File(translation.photoPath);
    return Semantics(
      button: true,
      label: l10n.walkTranslateShowPhoto,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(),
              body: InteractiveViewer(
                maxScale: 6,
                child: Center(child: Image.file(file)),
              ),
            ),
          ),
        ),
        child: SizedBox(
          height: _height,
          width: double.infinity,
          child: Image.file(
            file,
            fit: BoxFit.cover,
            alignment: Alignment(
              translation.rect.left + translation.rect.right - 1,
              translation.rect.top + translation.rect.bottom - 1,
            ),
            cacheWidth: 1080,
            errorBuilder: (_, _, _) => ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Center(child: Icon(Icons.broken_image_outlined)),
            ),
          ),
        ),
      ),
    );
  }
}
