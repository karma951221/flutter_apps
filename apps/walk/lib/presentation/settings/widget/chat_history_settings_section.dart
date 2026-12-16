import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/chat/chat_history_settings.dart';
import '../../../domain/chat/memory/chat_memorizer.dart';
import '../../../domain/chat/memory/chat_memory_settings.dart';
import '../../../domain/chat/memory/diary_memorizer.dart';
import '../../../domain/chat/memory/taste_profiler.dart';
import '../../../domain/chat/repository/chat_history_repository.dart';
import '../../../domain/chat/repository/wiki_repository.dart';
import '../../diary/page/diary_route.dart';
import '../cubit/chat_history_settings_cubit.dart';
import '../cubit/chat_history_settings_state.dart';
import '../page/chat_usage_page.dart';
import 'settings_widgets.dart';
import 'wiki_index_size_sheet.dart';

/// 물어보기 설정 화면에서 ChatSettingsSection 아래.
///
/// 대화 보관 기간 · 사용량 화면 바로가기 · 대화 모두 지우기 · 대화 자동 기억 · 일기 자동 기억 ·
/// 취향 프로필 · 위키 색인 크기 · 위키 모두 지우기.
/// cubit 은 이 섹션이 소유한다.
class ChatHistorySettingsSection extends StatelessWidget {
  const ChatHistorySettingsSection({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ChatHistorySettingsCubit(
      getIt<ChatHistorySettings>(),
      getIt<ChatHistoryRepository>(),
      getIt<WikiRepository>(),
      // 테스트 셸에는 없을 수 있다 — 없으면 스위치는 켬으로 보이고 저장하지 않는다.
      memory: getIt.isRegistered<ChatMemorySettings>()
          ? getIt<ChatMemorySettings>()
          : null,
      memorizer: getIt.isRegistered<ChatMemorizer>()
          ? getIt<ChatMemorizer>()
          : null,
      diaryMemorizer: getIt.isRegistered<DiaryMemorizer>()
          ? getIt<DiaryMemorizer>()
          : null,
      tasteProfiler: getIt.isRegistered<TasteProfiler>()
          ? getIt<TasteProfiler>()
          : null,
    )..load(),
    child: const _ChatHistorySettingsView(),
  );
}

class _ChatHistorySettingsView extends StatelessWidget {
  const _ChatHistorySettingsView();

  Future<void> _pickRetention(
    BuildContext context,
    ChatRetention current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ChatHistorySettingsCubit>();
    final picked = await SettingsChoiceSheet.show<ChatRetention>(
      context,
      title: l10n.walkChatHistoryRetention,
      current: current,
      options: [
        for (final r in ChatRetention.values) (r, retentionLabel(l10n, r)),
      ],
    );
    if (picked == null || cubit.isClosed) return;
    try {
      await cubit.setRetention(picked);
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        message: l10n.walkChatHistoryRetentionFailed,
        type: AppSnackBarType.error,
      );
    }
  }

  /// 자동 기억 스위치들(대화 · 일기 · 취향 프로필) — 저장 실패는 같은 스낵바.
  Future<void> _setSwitch(
    BuildContext context,
    Future<void> Function(ChatHistorySettingsCubit cubit) set,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ChatHistorySettingsCubit>();
    try {
      await set(cubit);
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        message: l10n.walkChatAutoMemoryFailed,
        type: AppSnackBarType.error,
      );
    }
  }

  Future<void> _deleteAll(BuildContext context, int count) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ChatHistorySettingsCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkChatHistoryDeleteAllTitle,
      content: l10n.walkChatHistoryDeleteAllBody(count),
      confirmLabel: l10n.walkChatHistoryDeleteAllConfirm,
    );
    if (!confirmed || cubit.isClosed) return;
    try {
      await cubit.deleteAllConversations();
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        message: l10n.walkChatHistoryDeleteAllFailed,
        type: AppSnackBarType.error,
      );
    }
  }

  Future<void> _pickWikiIndexSize(
    BuildContext context,
    ChatHistorySettingsState state,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ChatHistorySettingsCubit>();
    final picked = await showWikiIndexSizeSheet(
      context,
      current: state.wikiIndexSize,
      noteCount: state.wikiCount,
      indexChars: state.wikiIndexChars,
    );
    if (picked == null || cubit.isClosed) return;
    try {
      await cubit.setWikiIndexSize(picked);
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        message: l10n.walkChatWikiIndexSizeFailed,
        type: AppSnackBarType.error,
      );
    }
  }

  Future<void> _deleteAllWiki(BuildContext context, int count) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ChatHistorySettingsCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.walkChatWikiDeleteAllTitle,
      content: l10n.walkChatWikiDeleteAllBody(count),
      confirmLabel: l10n.walkChatWikiDeleteAllConfirm,
    );
    if (!confirmed || cubit.isClosed) return;
    try {
      await cubit.deleteAllWiki();
    } on Object {
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        message: l10n.walkChatWikiDeleteFailed,
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return BlocBuilder<ChatHistorySettingsCubit, ChatHistorySettingsState>(
      builder: (context, state) {
        final count = state.conversationCount;
        final wikiCount = state.wikiCount;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(l10n.walkChatHistorySettingsHeader),
            AppListTile(
              key: const Key('chat-history-retention'),
              leading: const Icon(Icons.auto_delete_outlined),
              title: Text(l10n.walkChatHistoryRetention),
              trailing: Text(retentionLabel(l10n, state.retention)),
              onTap: () => _pickRetention(context, state.retention),
            ),
            AppFootnote(l10n.walkChatHistoryRetentionNote),
            AppListTile(
              key: const Key('chat-history-usage'),
              leading: const Icon(Icons.bar_chart_outlined),
              title: Text(l10n.walkChatUsageTitle),
              onTap: () => pushDiaryRoute<void>(
                context,
                page: (_) => const ChatUsagePage(),
              ),
            ),
            AppListTile(
              key: const Key('chat-history-delete-all'),
              leading: Icon(
                Icons.delete_sweep_outlined,
                color: count > 0 ? error : null,
              ),
              title: Text(
                l10n.walkChatHistoryDeleteAll,
                style: count > 0 ? TextStyle(color: error) : null,
              ),
              enabled: count > 0,
              onTap: count > 0 ? () => _deleteAll(context, count) : null,
            ),
            AppSwitchTile(
              key: const Key('chat-history-auto-memory'),
              leading: const Icon(Icons.psychology_outlined),
              title: Text(l10n.walkChatAutoMemory),
              value: state.autoMemory,
              onChanged: (v) => _setSwitch(context, (c) => c.setAutoMemory(v)),
            ),
            AppFootnote(l10n.walkChatAutoMemoryNote),
            AppSwitchTile(
              key: const Key('chat-history-diary-memory'),
              leading: const Icon(Icons.auto_stories_outlined),
              title: Text(l10n.walkChatDiaryMemory),
              value: state.diaryMemory,
              onChanged: (v) =>
                  _setSwitch(context, (c) => c.setDiaryMemory(v)),
            ),
            AppSwitchTile(
              key: const Key('chat-history-taste-profile'),
              leading: const Icon(Icons.favorite_border),
              title: Text(l10n.walkChatTasteProfile),
              value: state.tasteProfile,
              onChanged: (v) =>
                  _setSwitch(context, (c) => c.setTasteProfile(v)),
            ),
            AppFootnote(
              l10n.walkChatMemoryAutoNote(
                DiaryMemorizer.initialWindow.inDays,
              ),
            ),
            AppListTile(
              key: const Key('chat-history-wiki-size'),
              leading: const Icon(Icons.format_list_numbered_outlined),
              title: Text(l10n.walkChatWikiIndexSize),
              trailing: Text(wikiIndexSizeLabel(l10n, state.wikiIndexSize)),
              onTap: () => _pickWikiIndexSize(context, state),
            ),
            AppListTile(
              key: const Key('chat-history-wiki-delete-all'),
              leading: Icon(
                Icons.delete_sweep_outlined,
                color: wikiCount > 0 ? error : null,
              ),
              title: Text(
                l10n.walkChatWikiDeleteAll,
                style: wikiCount > 0 ? TextStyle(color: error) : null,
              ),
              enabled: wikiCount > 0,
              onTap: wikiCount > 0
                  ? () => _deleteAllWiki(context, wikiCount)
                  : null,
            ),
          ],
        );
      },
    );
  }

  static String retentionLabel(AppLocalizations l10n, ChatRetention r) =>
      switch (r) {
        ChatRetention.never => l10n.walkChatHistoryRetentionNever,
        ChatRetention.day30 => l10n.walkChatHistoryRetention30d,
        ChatRetention.day90 => l10n.walkChatHistoryRetention90d,
      };
}
