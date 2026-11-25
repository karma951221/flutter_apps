import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../diary/format/diary_format.dart';
import '../../diary/widget/time_row.dart';

/// 일정 작성 화면의 시작 · 끝 한 줄 — 날짜와 시각을 따로 눌러 고른다. 종일이면 날짜만.
class EventTimeField extends StatelessWidget {
  const EventTimeField({
    required this.label,
    required this.value,
    required this.allDay,
    required this.now,
    required this.onChanged,
    this.error,
    this.dateKey,
    this.timeKey,
    super.key,
  });

  final String label;
  final DateTime value;
  final bool allDay;
  final DateTime now;

  /// null 이면 누르지 못한다.
  final ValueChanged<DateTime>? onChanged;

  /// 있으면 칸을 error 색으로, 아래에 이 글을 보인다.
  final String? error;
  final Key? dateKey;
  final Key? timeKey;

  /// 날짜 고르기의 범위. 이미 벗어난 날짜면 그 날짜까지 넓힌다.
  static final _firstDate = DateTime(1970);
  static final _lastDate = DateTime(2100, 12, 31);

  Future<void> _pickDate(
    BuildContext context,
    ValueChanged<DateTime> onChanged,
  ) async {
    FocusScope.of(context).unfocus();
    final day = DateTime(value.year, value.month, value.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: day.isBefore(_firstDate) ? day : _firstDate,
      lastDate: day.isAfter(_lastDate) ? day : _lastDate,
    );
    if (picked == null || !context.mounted) return;
    onChanged(
      DateTime(picked.year, picked.month, picked.day, value.hour, value.minute),
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    ValueChanged<DateTime> onChanged,
  ) async {
    FocusScope.of(context).unfocus();
    final time = await EntryTimeSheet.show(
      context,
      initial: TimeOfDay.fromDateTime(value),
    );
    if (time == null || !context.mounted) return;
    onChanged(
      DateTime(value.year, value.month, value.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = this.error;
    final onChanged = this.onChanged;
    final style = error == null
        ? null
        : TextButton.styleFrom(foregroundColor: theme.colorScheme.error);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: theme.textTheme.bodyLarge),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    AppButton.text(
                      key: dateKey,
                      label: DiaryFormat.dateWithWeekday(l10n, value, now),
                      compact: true,
                      style: style,
                      onPressed: onChanged == null
                          ? null
                          : () => unawaited(_pickDate(context, onChanged)),
                    ),
                    if (!allDay)
                      AppButton.text(
                        key: timeKey,
                        label: DiaryFormat.time(context, value),
                        compact: true,
                        style: style,
                        onPressed: onChanged == null
                            ? null
                            : () => unawaited(_pickTime(context, onChanged)),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
