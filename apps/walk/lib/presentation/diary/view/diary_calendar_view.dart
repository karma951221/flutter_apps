import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/diary/ai_fill/diary_form_tools.dart';
import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/story.dart';
import '../../../domain/diary/view/diary_folders.dart';
import '../../../domain/schedule/repository/schedule_preferences.dart';
import '../page/entry_editor_page.dart';
import '../widget/diary_feed.dart';

/// 일기 달력 보기: 한 달 칸에 그날 기록 수를 점으로, 고른 날의 기록을 아래 피드로.
/// 주 시작 요일은 일정 달력 설정을 따른다(없으면 일요일).
class DiaryCalendarView extends StatefulWidget {
  const DiaryCalendarView({
    required this.entries,
    required this.stories,
    super.key,
  });

  final List<DiaryEntry> entries;
  final Map<String, Story> stories;

  @override
  State<DiaryCalendarView> createState() => _DiaryCalendarViewState();
}

class _DiaryCalendarViewState extends State<DiaryCalendarView> {
  late DateTime _today;
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = getIt<Clock>().now();
    _today = DiaryFolders.dayOf(now);
    _month = DateTime(now.year, now.month);
    _selected = _today;
  }

  int get _weekStart {
    try {
      if (getIt.isRegistered<SchedulePreferences>()) {
        return getIt<SchedulePreferences>().weekStart;
      }
    } catch (_) {}
    return DateTime.sunday;
  }

  void _moveMonth(int delta) => setState(() {
    _month = DateTime(_month.year, _month.month + delta);
    // 고른 날이 보이는 달에 없으면 그 달 1일(이번 달이면 오늘)로.
    if (_selected.year != _month.year || _selected.month != _month.month) {
      _selected = _month.year == _today.year && _month.month == _today.month
          ? _today
          : _month;
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final byDay = DiaryFolders.byDay(widget.entries);
    final dayEntries = byDay[_selected] ?? const <DiaryEntry>[];
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MonthHeader(
          month: _month,
          onPrev: () => _moveMonth(-1),
          onNext: () => _moveMonth(1),
          onToday: _month.year == _today.year && _month.month == _today.month
              ? null
              : () => setState(() {
                  _month = DateTime(_today.year, _today.month);
                  _selected = _today;
                }),
        ),
        DiaryMonthGrid(
          month: _month,
          today: _today,
          selected: _selected,
          weekStart: _weekStart,
          counts: {for (final e in byDay.entries) e.key: e.value.length},
          onSelect: (day) => setState(() => _selected = day),
        ),
        AppSectionHeader(
          DateFormat.MMMEd(l10n.localeName).format(_selected),
          trailing: dayEntries.isEmpty
              ? null
              : Text(l10n.walkDiaryCalendarCount(dayEntries.length)),
        ),
        if (dayEntries.isEmpty) ...[
          AppFootnote(l10n.walkDiaryCalendarEmptyDay),
          if (!_selected.isAfter(_today))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: AppButton.text(
                  key: const Key('diary-calendar-write'),
                  compact: true,
                  label: l10n.walkDiaryCalendarWriteDay,
                  onPressed: () => unawaited(_writeOn(context, _selected)),
                ),
              ),
            ),
        ],
      ],
    );
    return DiaryFeed(
      key: const Key('diary-calendar'),
      entries: dayEntries,
      stories: widget.stories,
      header: header,
    );
  }

  /// 고른 날의 기록 쓰기 — 오늘이면 지금, 지난 날이면 그날 지금 시각.
  Future<void> _writeOn(BuildContext context, DateTime day) {
    final now = getIt<Clock>().now();
    final at = day == _today
        ? null
        : DateTime(day.year, day.month, day.day, now.hour, now.minute);
    return openEntryEditor(
      context,
      fill: DiaryFillDraft(body: '', occurredAt: at),
    ).then((_) {});
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.onPrev,
    required this.onNext,
    this.onToday,
  });

  final DateTime month;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          IconButton(
            key: const Key('diary-calendar-prev'),
            icon: const Icon(Icons.chevron_left),
            tooltip: l10n.walkDiaryCalendarPrev,
            onPressed: onPrev,
          ),
          Expanded(
            child: Text(
              DateFormat.yMMMM(l10n.localeName).format(month),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            key: const Key('diary-calendar-next'),
            icon: const Icon(Icons.chevron_right),
            tooltip: l10n.walkDiaryCalendarNext,
            onPressed: onNext,
          ),
          if (onToday != null)
            AppButton.text(
              key: const Key('diary-calendar-today'),
              compact: true,
              label: l10n.walkDiaryCalendarToday,
              onPressed: onToday,
            ),
        ],
      ),
    );
  }
}

/// 한 달 칸. 날짜 아래 그날 기록 수만큼 점(최대 [maxDots]), 넘으면 숫자.
class DiaryMonthGrid extends StatelessWidget {
  const DiaryMonthGrid({
    required this.month,
    required this.today,
    required this.selected,
    required this.weekStart,
    required this.counts,
    required this.onSelect,
    super.key,
  });

  final DateTime month;
  final DateTime today;
  final DateTime selected;

  /// 주 첫 요일(`DateTime.monday` ~ `DateTime.sunday`).
  final int weekStart;
  final Map<DateTime, int> counts;
  final ValueChanged<DateTime> onSelect;

  static const maxDots = 3;
  static const _dot = AppSpacing.xs + 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lead = (DateTime(month.year, month.month).weekday - weekStart) % 7;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final rows = ((lead + days) / 7).ceil();
    final weekdayFormat = DateFormat.E(l10n.localeName);
    final dayLabel = DateFormat.MMMd(l10n.localeName);

    Widget cell(int index) {
      final n = index - lead + 1;
      if (n < 1 || n > days) return const SizedBox.shrink();
      final day = DateTime(month.year, month.month, n);
      final count = counts[day] ?? 0;
      final isSelected = day == selected;
      final isToday = day == today;
      return Semantics(
        button: true,
        selected: isSelected,
        label: count == 0
            ? dayLabel.format(day)
            : '${dayLabel.format(day)}, ${l10n.walkDiaryCalendarCount(count)}',
        excludeSemantics: true,
        child: InkWell(
          key: Key('diary-day-${day.day}'),
          borderRadius: AppRadius.smAll,
          onTap: () => onSelect(day),
          child: Ink(
            decoration: BoxDecoration(
              color: isSelected ? scheme.primaryContainer : null,
              borderRadius: AppRadius.smAll,
              border: isToday && !isSelected
                  ? Border.all(color: scheme.primary)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$n',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isSelected ? scheme.onPrimaryContainer : null,
                    fontWeight: isToday ? FontWeight.bold : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs / 2),
                SizedBox(
                  height: _dot,
                  child: count > maxDots
                      ? Text(
                          '$count',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            height: 1,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < count; i++)
                              Container(
                                width: _dot,
                                height: _dot,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs / 4,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      weekdayFormat.format(
                        // 2024-01-01 은 월요일.
                        DateTime(2024, 1, (weekStart - 1 + i) % 7 + 1),
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var r = 0; r < rows; r++)
            SizedBox(
              height: AppSpacing.xl + AppSpacing.md,
              child: Row(
                children: [
                  for (var c = 0; c < 7; c++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs / 4),
                        child: cell(r * 7 + c),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
