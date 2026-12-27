import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translation.dart';
import '../../../domain/translate/translation_repository.dart';
import '../../../domain/translate/translation_search.dart';
import '../../../domain/translate/translator.dart';
import '../../settings/open_settings.dart';
import '../format/translate_format.dart';
import '../widget/translate_add_sheet.dart';
import '../widget/translation_history_card.dart';

/// 찾기에 걸린 기록. 찾는 말이 없으면 [match] 는 null.
typedef _Hit = ({Translation translation, String? match});

/// 도구 탭 › 번역(D6) — 번역 기록(찾기 칸 · 언어 조합 칩 · 달마다 사진 카드). 새 번역은 셸의
/// ＋([TranslateNewButton])가 연다.
///
/// 키가 없으면 맨 위에 키 안내(물어보기 설정으로) — 기록은 그대로 본다. 보일 때마다([active]) 키 · 연결을 다시 본다.
class TranslatePage extends StatefulWidget {
  const TranslatePage({required this.active, super.key});

  final bool active;

  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  final _translator = getIt<Translator>();
  late final Stream<List<Translation>> _all = getIt<TranslationRepository>()
      .watchAll();

  TranslateAvailability? _availability;

  final _query = TextEditingController();

  /// 고른 언어 조합. null 이면 전체.
  LanguagePair? _pair;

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

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final a = await _translator.availability();
    if (mounted) setState(() => _availability = a);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // 앱바는 도구 탭이 그린다.
    body: _availability == null
        ? const AppLoading(delayed: true)
        : StreamBuilder<List<Translation>>(
            stream: _all,
            builder: (context, snap) => _content(context, snap.data),
          ),
  );

  Widget _content(BuildContext context, List<Translation>? all) {
    final l10n = AppLocalizations.of(context);
    final hasKey = _availability is! TranslateNoKey;
    // 기록을 읽기 전(로컬이라 바로 온다)에는 비워 둔다 — 목록 안의 AppLoading 은 높이가 무한이다.
    final records = all ?? const <Translation>[];
    final pairs = countLanguagePairs(records);
    // 고른 조합의 마지막 기록을 지웠으면 전체로 돌아간다.
    final pair = pairs.any((p) => p.pair == _pair) ? _pair : null;
    final query = _query.text.trim();
    final shown = <_Hit>[
      for (final t in records)
        if (pair == null || languagePairOf(t) == pair)
          if (query.isEmpty)
            (translation: t, match: null)
          else if (findInTranslation(t, query) case final match?)
            (translation: t, match: match),
    ];
    final head = [
      if (!hasKey) _noKey(l10n),
      if (records.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.sm),
        _searchField(l10n),
        // 조합이 하나뿐이면 거를 것이 없다.
        if (pairs.length > 1) _pairChips(l10n, records.length, pairs, pair),
      ],
      if (all != null && records.isEmpty && hasKey)
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppPlaceholder(
            icon: Icons.restaurant_menu_outlined,
            message: l10n.walkTranslateEmpty,
            actionLabel: l10n.walkTranslateNew,
            onAction: () => unawaited(addTranslation(context)),
          ),
        ),
      if (records.isNotEmpty && shown.isEmpty)
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppPlaceholder(
            icon: Icons.search_off,
            message: l10n.walkTranslateSearchEmpty,
          ),
        ),
    ];
    final rows = _rows(shown);
    return ListView.builder(
      // ＋ 가 마지막 카드를 가리지 않게.
      padding: const EdgeInsets.only(bottom: AppSpacing.xl * 3),
      // 기록이 수백 건이어도 보이는 것만 그린다. 끝은 안내 한 줄.
      itemCount: head.length + rows.length + (rows.isEmpty ? 0 : 1),
      itemBuilder: (context, index) {
        if (index < head.length) return head[index];
        final row = index - head.length;
        return row == rows.length
            ? AppFootnote(l10n.walkTranslateHistoryHint)
            : rows[row]();
      },
    );
  }

  /// 달 머리와, 두 장씩 놓은 카드 줄. 줄은 보일 때 만든다.
  List<Widget Function()> _rows(List<_Hit> hits) {
    final month = DateFormat.yMMMM(AppLocalizations.of(context).localeName);
    final rows = <Widget Function()>[];
    var start = 0;
    while (start < hits.length) {
      final at = hits[start].translation.createdAt;
      var end = start + 1;
      bool sameMonth(DateTime d) => d.year == at.year && d.month == at.month;
      while (end < hits.length && sameMonth(hits[end].translation.createdAt)) {
        end++;
      }
      rows.add(() => AppSectionHeader(month.format(at)));
      for (var i = start; i < end; i += 2) {
        final left = hits[i];
        final right = i + 1 < end ? hits[i + 1] : null;
        rows.add(() => _cards(left, right));
      }
      start = end;
    }
    return rows;
  }

  Widget _cards(_Hit left, _Hit? right) {
    Widget card(_Hit hit) => TranslationHistoryCard(
      translation: hit.translation,
      match: hit.match,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      // 글이 한 줄 · 두 줄로 달라도 두 장의 아래가 맞게.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Expanded(child: card(left)),
            Expanded(
              child: right == null ? const SizedBox.shrink() : card(right),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noKey(AppLocalizations l10n) {
    final open = settingsOpener(context, SettingsTarget.chat);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: AppPlaceholder(
        icon: Icons.key_outlined,
        message: l10n.walkTranslateNoKey,
        actionLabel: open == null ? null : l10n.walkTranslateOpenChatSettings,
        onAction: open,
      ),
    );
  }

  static const _searchBorder = OutlineInputBorder(
    borderRadius: AppRadius.lgAll,
    borderSide: BorderSide.none,
  );

  Widget _searchField(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    child: TextField(
      key: const Key('translate-search-field'),
      controller: _query,
      textInputAction: TextInputAction.search,
      // 칩 · 목록을 누르면 키보드를 내린다.
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: l10n.walkTranslateSearchHint,
        prefixIcon: const Icon(Icons.search),
        // 기록이 주인공이라 테두리 대신 옅은 바탕으로.
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        border: _searchBorder,
        enabledBorder: _searchBorder,
        focusedBorder: _searchBorder,
        suffixIcon: _query.text.isEmpty
            ? null
            : IconButton(
                key: const Key('translate-search-clear'),
                tooltip: l10n.walkTranslateSearchClear,
                icon: const Icon(Icons.close),
                onPressed: () => setState(_query.clear),
              ),
      ),
    ),
  );

  Widget _pairChips(
    AppLocalizations l10n,
    int total,
    List<({LanguagePair pair, int count})> pairs,
    LanguagePair? selected,
  ) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        for (final (:pair, :count) in <({LanguagePair? pair, int count})>[
          (pair: null, count: total),
          ...pairs,
        ])
          ChoiceChip(
            label: Text(
              '${pair == null ? l10n.walkTranslateAllPairs : languagePairLabel(pair)} $count',
            ),
            selected: pair == selected,
            showCheckmark: false,
            onSelected: (_) => setState(() => _pair = pair),
          ),
      ],
    ),
  );
}
