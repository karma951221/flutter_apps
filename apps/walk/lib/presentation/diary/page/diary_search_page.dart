import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/entry_filter.dart';
import '../../../domain/diary/entity/named_count.dart';
import '../../../domain/diary/repository/diary_repository.dart';
import '../cubit/diary_search_cubit.dart';
import '../cubit/diary_search_state.dart';
import '../format/diary_format.dart';
import '../viewer/story_viewer_page.dart';
import '../widget/entry_media_view.dart';
import '../widget/highlighted_text.dart';
import '../widget/story_row.dart';
import 'diary_route.dart';
import 'filtered_entries_page.dart';
import 'story_page.dart';

/// 일기 검색을 연다. 일기 잠금에 묶인 화면([pushDiaryRoute])이라 다시 잠기면 가려진다.
Future<void> openDiarySearch(BuildContext context) =>
    pushDiaryRoute<void>(context, page: (_) => const DiarySearchPage());

/// 일기 검색(스펙 §6.4): 입력칸 하나로 글 · 스토리 · 해시태그 · 장소를 함께 찾아 한 목록에
/// 묶음(섹션)으로 보인다 — 해시태그 · 장소(칩) · 스토리처럼 짧은 묶음이 위, 글(카드)이 아래.
///
/// 글 결과는 그 기록부터 뷰어로, 스토리 결과는 스토리 페이지로, 해시태그 · 장소는 모아보기를 연다.
class DiarySearchPage extends StatefulWidget {
  const DiarySearchPage({super.key});

  @override
  State<DiarySearchPage> createState() => _DiarySearchPageState();
}

class _DiarySearchPageState extends State<DiarySearchPage> {
  DiarySearchCubit? _cubit;
  final _controller = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 기본 스토리를 찾을 이름이 l10n 에 있다 — 처음 한 번만 만든다.
    _cubit ??= DiarySearchCubit(
      getIt<DiaryRepository>(),
      dailyTitle: AppLocalizations.of(context).walkDiaryDailyStoryTitle,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    unawaited(_cubit?.close());
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _cubit!.setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = _cubit!;
    return BlocProvider.value(
      value: cubit,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.walkDiarySearchHint,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
            onChanged: cubit.setQuery,
          ),
          actions: [
            BlocSelector<DiarySearchCubit, DiarySearchState, bool>(
              selector: (s) => s.query.isNotEmpty,
              builder: (context, hasText) => hasText
                  ? IconButton(
                      key: const ValueKey('diary-search-clear'),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        body: BlocBuilder<DiarySearchCubit, DiarySearchState>(
          builder: (context, state) => _Body(state: state),
        ),
      ),
    );
  }
}

/// 안내 · 로딩 · 결과 중 하나.
class _Body extends StatelessWidget {
  const _Body({required this.state});

  final DiarySearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (state.failed) {
      return CenteredPlaceholder(
        icon: Icons.error_outline,
        message: l10n.walkDiaryLoadError,
      );
    }
    final term = state.query.trim();
    if (term.isEmpty) {
      return CenteredPlaceholder(
        icon: Icons.search,
        message: l10n.walkDiarySearchPrompt,
      );
    }
    // 아직 지금 입력의 결과가 다 오지 않았으면(디바운스 · 조회 중) 옛 결과를 두지 않고
    // 잠깐 비워 두다가, 길어지면 읽는 중을 보인다.
    if (state.loading || state.searched != term) {
      return const AppLoading(delayed: true);
    }
    if (state.isEmpty) {
      return CenteredPlaceholder(
        icon: Icons.search_off,
        message: l10n.walkDiarySearchNoResults,
      );
    }
    // 새 검색어면 펼친 묶음을 처음으로 되돌린다.
    return _Results(key: ValueKey(state.searched), state: state);
  }
}

/// 남은 영역(키보드가 올라오면 그 위)의 정중앙에 놓는 [AppPlaceholder]. 영역보다 크면
/// (큰 글자 · 작은 화면) 스크롤된다.
@visibleForTesting
class CenteredPlaceholder extends StatelessWidget {
  const CenteredPlaceholder({
    required this.icon,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: constraints.maxWidth,
          minHeight: constraints.maxHeight,
        ),
        child: Center(
          child: AppPlaceholder(icon: icon, message: message),
        ),
      ),
    ),
  );
}

/// 결과 묶음.
enum _Group { tag, place, story }

/// 네 묶음을 한 목록에. 해시태그 · 장소 · 스토리는 처음 몇 개만, 머리의 '더 보기'로 그 자리에서
/// 펼친다. 글은 전부.
class _Results extends StatefulWidget {
  const _Results({required this.state, super.key});

  final DiarySearchState state;

  @override
  State<_Results> createState() => _ResultsState();
}

class _ResultsState extends State<_Results> {
  /// 접힌 칩 묶음이 처음 보이는 수.
  static const _chipLimit = 8;

  /// 접힌 스토리 묶음이 처음 보이는 수.
  static const _storyLimit = 3;

  final Set<_Group> _expanded = {};

  /// 묶음 머리. [total] 이 [limit] 보다 많고 아직 접혀 있으면 '더 보기'를 단다.
  Widget _header(String name, int total, {_Group? group, int? limit}) {
    final l10n = AppLocalizations.of(context);
    final canExpand =
        group != null &&
        limit != null &&
        total > limit &&
        !_expanded.contains(group);
    return AppSectionHeader(
      l10n.walkDiarySearchSection(name, total),
      trailing: canExpand
          ? AppButton.text(
              key: ValueKey('diary-search-more-${group.name}'),
              label: l10n.walkDiaryShowMore,
              compact: true,
              onPressed: () => setState(() => _expanded.add(group)),
            )
          : null,
    );
  }

  List<T> _visible<T>(List<T> all, _Group group, int limit) =>
      _expanded.contains(group) ? all : all.take(limit).toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = widget.state;
    final query = s.searched;
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (s.tags.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _header(
              l10n.walkDiarySearchTabTag,
              s.tags.length,
              group: _Group.tag,
              limit: _chipLimit,
            ),
          ),
          SliverToBoxAdapter(
            child: _ChipGroup(
              children: [
                for (final t in _visible(s.tags, _Group.tag, _chipLimit))
                  _CountChip(
                    icon: Icons.tag,
                    label: l10n.walkDiaryTag(t.name),
                    query: query,
                    item: t,
                    filter: EntryFilter.tag(t.name),
                  ),
              ],
            ),
          ),
        ],
        if (s.places.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _header(
              l10n.walkDiarySearchTabPlace,
              s.places.length,
              group: _Group.place,
              limit: _chipLimit,
            ),
          ),
          SliverToBoxAdapter(
            child: _ChipGroup(
              children: [
                for (final p in _visible(s.places, _Group.place, _chipLimit))
                  _CountChip(
                    icon: Icons.place_outlined,
                    label: p.name,
                    query: query,
                    item: p,
                    filter: EntryFilter.place(p.name),
                  ),
              ],
            ),
          ),
        ],
        if (s.stories.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _header(
              l10n.walkDiarySearchTabStory,
              s.stories.length,
              group: _Group.story,
              limit: _storyLimit,
            ),
          ),
          SliverList.list(
            children: [
              for (final m in _visible(s.stories, _Group.story, _storyLimit))
                StoryRow(
                  story: m.story,
                  now: getIt<Clock>().now(),
                  count: m.count,
                  onTap: () => unawaited(openStoryPage(context, m.story.id)),
                ),
            ],
          ),
        ],
        if (s.bodyResults.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _header(l10n.walkDiarySearchTabBody, s.bodyResults.length),
          ),
          SliverList.builder(
            itemCount: s.bodyResults.length,
            itemBuilder: (context, i) =>
                _BodyCard(entry: s.bodyResults[i], query: query),
          ),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: AppSpacing.md)),
      ],
    );
  }
}

/// 칩 묶음 — 줄을 넘기며 감싼다.
class _ChipGroup extends StatelessWidget {
  const _ChipGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: children,
    ),
  );
}

/// 해시태그 · 장소 칩: 이름(일치 강조) + 쓴 기록 수. 누르면 그 모아보기.
class _CountChip extends StatelessWidget {
  const _CountChip({
    required this.icon,
    required this.label,
    required this.query,
    required this.item,
    required this.filter,
  });

  final IconData icon;
  final String label;
  final String query;
  final NamedCount item;
  final EntryFilter filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label:
          '$label, ${AppLocalizations.of(context).walkDiaryEntryCount(item.count)}',
      excludeSemantics: true,
      button: true,
      child: ActionChip(
        avatar: Icon(icon),
        label: Text.rich(
          TextSpan(
            children: [
              ..._highlighted(label, query, theme),
              TextSpan(
                text: ' ${item.count}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onPressed: () => unawaited(openFilteredEntries(context, filter)),
      ),
    );
  }
}

/// [text] 를 [query] 일치 부분만 굵게 · primary 로 나눈 조각들 — [HighlightedText] 와 같은 규칙.
/// 칩 이름 뒤에 개수를 같은 줄로 붙이려고 조각으로 쓴다.
List<TextSpan> _highlighted(String text, String query, ThemeData theme) {
  final strong = TextStyle(
    fontWeight: FontWeight.bold,
    color: theme.colorScheme.primary,
  );
  final spans = <TextSpan>[];
  var at = 0;
  for (final (start, end) in matchRanges(text, query)) {
    if (start > at) spans.add(TextSpan(text: text.substring(at, start)));
    spans.add(TextSpan(text: text.substring(start, end), style: strong));
    at = end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return spans;
}

/// 글 결과 카드 한 장 = 기록 하나: 날짜 시각 · 일치 부분이 보이는 조각(강조) · 사진이 있으면
/// 오른쪽 썸네일. 누르면 그 기록부터 뷰어.
class _BodyCard extends StatelessWidget {
  const _BodyCard({required this.entry, required this.query});

  final DiaryEntry entry;
  final String query;

  /// 썸네일 한 변. 시각 토큰이 아니라 이 카드의 크기다.
  static const _thumb = 56.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final at = entry.occurredAt;
    final media = entry.media;
    return Card(
      key: ValueKey('diary-search-entry-${entry.id}'),
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => unawaited(
          openStoryViewer(
            context,
            ViewerSource.stories([entry.storyId]),
            entryId: entry.id,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.walkDiaryEntryDateTime(
                        DiaryFormat.date(l10n, at, getIt<Clock>().now()),
                        DiaryFormat.time(context, at),
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    HighlightedText(
                      matchSnippet(entry.body, query),
                      query: query,
                      maxLines: 3,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (media.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.md),
                ClipRRect(
                  borderRadius: AppRadius.smAll,
                  child: SizedBox.square(
                    dimension: _thumb,
                    child: EntryMediaView(media: media.first),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
