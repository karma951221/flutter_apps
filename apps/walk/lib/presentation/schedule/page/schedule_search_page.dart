import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/usecase/schedule_use_case.dart';
import '../cubit/schedule_search_cubit.dart';
import '../cubit/schedule_search_state.dart';
import '../format/schedule_format.dart';
import '../widget/category_dot.dart';
import 'event_detail_page.dart';

/// 일정 검색(스펙 §5.1): 입력칸 하나로 제목 · 메모 · 장소를 찾는다. 지난 일정도, 숨긴 분류도
/// 찾고 휴지통은 찾지 않는다. 반복 일정은 시리즈 하나로 — 다음 회차(없으면 마지막 회차)가 보이고,
/// 누르면 그 회차의 상세가 열린다. 일기와 달리 잠금 밖이다.
class ScheduleSearchPage extends StatefulWidget {
  const ScheduleSearchPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const ScheduleSearchPage()));

  @override
  State<ScheduleSearchPage> createState() => _ScheduleSearchPageState();
}

class _ScheduleSearchPageState extends State<ScheduleSearchPage> {
  late final _cubit = ScheduleSearchCubit(getIt<ScheduleUseCase>());

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.walkScheduleSearchHint,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
            onChanged: _cubit.setQuery,
          ),
        ),
        body: BlocBuilder<ScheduleSearchCubit, ScheduleSearchState>(
          builder: (context, state) => _Results(state: state),
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.state});

  final ScheduleSearchState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final term = state.query.trim();
    if (term.isEmpty) {
      return AppPlaceholder(
        icon: Icons.search,
        message: l10n.walkScheduleSearchPrompt,
      );
    }
    if (state.failed) {
      return AppPlaceholder(
        icon: Icons.error_outline,
        message: l10n.walkScheduleLoadFailed,
        actionLabel: l10n.commonRetry,
        onAction: () => unawaited(context.read<ScheduleSearchCubit>().retry()),
      );
    }
    if (state.results.isEmpty) {
      // 지금 입력의 답이 아직 안 왔으면(디바운스 · 읽는 중) 잠깐 비워 두고, 길어지면 로딩을 보인다.
      if (state.loading || state.searched != term) {
        return const AppLoading(delayed: true);
      }
      return AppPlaceholder(
        icon: Icons.search_off,
        message: l10n.walkScheduleSearchNoResults,
      );
    }
    final now = getIt<Clock>().now();
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: state.results.length,
      itemBuilder: (context, i) =>
          _Row(occurrence: state.results[i], state: state, now: now),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.occurrence,
    required this.state,
    required this.now,
  });

  final Occurrence occurrence;
  final ScheduleSearchState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = occurrence.content;
    final day = dayOf(c.start);
    final when =
        '${ScheduleFormat.dayLabel(l10n, day, now)} '
        '${ScheduleFormat.timeRange(context, occurrence, day)}';
    return ListTileTheme.merge(
      // 띠는 아이콘보다 좁다 — 글자를 띠 옆으로 당긴다.
      minLeadingWidth: AppSpacing.xs,
      child: AppListTile(
        leading: CategoryDot(state.categories.of(c.categoryId)),
        title: Text(c.title),
        subtitle: Text(c.place.isEmpty ? when : '$when · ${c.place}'),
        trailing: occurrence.repeats
            ? Icon(Icons.repeat, semanticLabel: l10n.walkScheduleRepeats)
            : null,
        onTap: () => unawaited(
          EventDetailPage.open(
            context,
            eventId: occurrence.eventId,
            occurrenceDay: occurrence.occurrenceDay,
          ),
        ),
      ),
    );
  }
}
