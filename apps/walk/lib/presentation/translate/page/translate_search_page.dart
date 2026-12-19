import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/translate/translation.dart';
import '../../../domain/translate/translation_repository.dart';
import '../../../domain/translate/translation_search.dart';
import '../widget/translation_history_tile.dart';

/// 번역 기록 찾기(설계 §4) — 가게 이름 · 원문 · 번역 · 읽는 법 · 설명. 일정 찾기와 같은 모양(앱바 입력 칸).
class TranslateSearchPage extends StatefulWidget {
  const TranslateSearchPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const TranslateSearchPage()));

  @override
  State<TranslateSearchPage> createState() => _TranslateSearchPageState();
}

class _TranslateSearchPageState extends State<TranslateSearchPage> {
  late final Stream<List<Translation>> _all = getIt<TranslationRepository>()
      .watchAll();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('translate-search-field'),
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.walkTranslateSearchHint,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
          onChanged: (q) => setState(() => _query = q),
        ),
      ),
      body: StreamBuilder<List<Translation>>(
        stream: _all,
        builder: (context, snap) {
          final all = snap.data;
          if (all == null || _query.trim().isEmpty) {
            return const SizedBox.shrink();
          }
          final hits = [
            for (final t in all)
              if (matchesTranslation(t, _query)) t,
          ];
          if (hits.isEmpty) {
            return AppPlaceholder(
              icon: Icons.search_off,
              message: l10n.walkTranslateSearchEmpty,
            );
          }
          return ListView(
            children: [
              for (final t in hits) TranslationHistoryTile(translation: t),
            ],
          );
        },
      ),
    );
  }
}
