import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/repository/diary_repository.dart';
import '../../../domain/diary/view/diary_folders.dart';
import '../cubit/diary_timeline_cubit.dart';
import '../cubit/diary_timeline_state.dart';
import '../page/diary_route.dart';
import '../widget/diary_feed.dart';

/// 달 폴더 하나를 연다(일기 잠금 아래).
Future<void> openMonthEntries(BuildContext context, DateTime month) =>
    pushDiaryRoute<void>(context, page: (_) => MonthEntriesPage(month: month));

/// 한 달의 기록 피드. 열린 채로 기록이 바뀌면 따라간다.
class MonthEntriesPage extends StatefulWidget {
  const MonthEntriesPage({required this.month, super.key});

  final DateTime month;

  @override
  State<MonthEntriesPage> createState() => _MonthEntriesPageState();
}

class _MonthEntriesPageState extends State<MonthEntriesPage> {
  late final _cubit = DiaryTimelineCubit(getIt<DiaryRepository>())..start();

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMM(l10n.localeName).format(widget.month)),
      ),
      body: BlocBuilder<DiaryTimelineCubit, DiaryTimelineState>(
        bloc: _cubit,
        builder: (context, state) {
          if (state.failed) {
            return AppPlaceholder(
              icon: Icons.error_outline,
              message: l10n.walkDiaryLoadError,
            );
          }
          if (state.loading) return const AppLoading(delayed: true);
          final entries = DiaryFolders.inMonth(state.entries, widget.month);
          if (entries.isEmpty) {
            return AppPlaceholder(
              icon: Icons.folder_off_outlined,
              message: l10n.walkDiaryFolderEmpty,
            );
          }
          return DiaryFeed(
            entries: entries,
            stories: {
              for (final s in [...state.openStories, ...state.archived])
                s.id: s,
            },
          );
        },
      ),
    );
  }
}
