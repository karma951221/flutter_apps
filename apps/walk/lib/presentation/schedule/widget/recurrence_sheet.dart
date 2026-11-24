import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/recurrence.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../diary/format/diary_format.dart';
import '../format/schedule_format.dart';

/// 고른 반복. `rule` 이 null 이면 안 함.
typedef RecurrenceChoice = ({Recurrence? rule});

/// 직접 정하는 간격 · 횟수의 한도.
const _maxInterval = 99;
const _maxCount = 999;

/// 반복 고르기 시트 — 안 함 · 매일 · 매주 · 매월(시작일에 맞는 것들) · 매년 · 직접.
class RecurrenceSheet extends StatelessWidget {
  const RecurrenceSheet._(this._rules);

  final _Rules _rules;

  /// [current] 는 지금 고른 규칙, [opened] 는 손대기 전의 규칙. 새 매주 규칙의 기준 주는 [weekStart]
  /// (설정)이고, 두 규칙과 매주 부분이 같으면 그 기준 주를 지킨다. 닫으면 null.
  static Future<RecurrenceChoice?> show(
    BuildContext context, {
    required DateTime start,
    required Recurrence? current,
    required Recurrence? opened,
    required int weekStart,
    required DateTime now,
  }) async {
    final rules = _Rules(
      start: start,
      current: current,
      opened: opened,
      weekStart: weekStart,
    );
    final pick = await showAppSheet<({RecurrenceChoice? choice})>(
      context: context,
      builder: (_) => RecurrenceSheet._(rules),
    );
    if (pick == null || !context.mounted) return null;
    if (pick.choice case final choice?) return choice;
    final rule = await showAppSheet<Recurrence>(
      context: context,
      builder: (_) => _CustomRecurrenceSheet(rules: rules, now: now),
    );
    return rule == null ? null : (rule: rule);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final presets = _rules.presets;
    final current = _rules.current;
    final selected = presets.where(_rules.isCurrent).firstOrNull;
    final custom = current != null && selected == null;
    void pop(RecurrenceChoice? choice) =>
        Navigator.of(context).pop((choice: choice));
    return AppSheetScaffold(
      title: l10n.walkScheduleRepeats,
      children: [
        AppSelectTile(
          title: Text(l10n.walkScheduleRepeatNone),
          selected: current == null,
          onTap: () => pop((rule: null)),
        ),
        for (final preset in presets)
          AppSelectTile(
            title: Text(_rules.label(l10n, preset)),
            selected: preset == selected,
            onTap: () => pop((rule: _rules.settle(preset))),
          ),
        AppSelectTile(
          title: Text(l10n.walkScheduleRepeatCustom),
          subtitle: custom ? Text(_rules.label(l10n, current)) : null,
          selected: custom,
          onTap: () => pop(null),
        ),
      ],
    );
  }
}

/// 시트가 만드는 규칙들의 기준 — 시작일 · 지금 규칙 · 손대기 전의 규칙.
class _Rules {
  _Rules({
    required this.start,
    required this.current,
    required this.opened,
    required this.weekStart,
  });

  final DateTime start;
  final Recurrence? current;
  final Recurrence? opened;
  final int weekStart;

  late final List<Recurrence> presets = [
    const Recurrence(freq: RecurFreq.daily),
    Recurrence(freq: RecurFreq.weekly, weekdays: {start.weekday}),
    for (final by in monthlyChoices(start))
      Recurrence(freq: RecurFreq.monthly, monthly: by),
    const Recurrence(freq: RecurFreq.yearly),
  ];

  /// 매월의 고를 거리 — 시작일에 맞는 것과, 지금 규칙의 것.
  late final List<MonthlyBy> monthly = {
    ...monthlyChoices(start),
    ?current?.monthly,
  }.toList();

  String label(AppLocalizations l10n, Recurrence rule) =>
      ScheduleFormat.recurrence(l10n, rule, start: start, weekStart: weekStart);

  bool isCurrent(Recurrence rule) => switch (current) {
    null => false,
    final current => _sameRule(current, rule),
  };

  /// 요일 · 날을 적지 않은 규칙(시작일을 따른다)은 적어 준다.
  Recurrence explicit(Recurrence r) => switch (r.freq) {
    RecurFreq.weekly when r.weekdays.isEmpty => r.copyWith(
      weekdays: {start.weekday},
    ),
    RecurFreq.monthly when r.monthly == null => r.copyWith(
      monthly: MonthlyBy.day(start.day),
    ),
    _ => r,
  };

  /// 돌려줄 규칙 — 있던 규칙과 같은 뜻이면 그 규칙 그대로(바꾼 것이 아니다), 매주 부분이 같으면 그
  /// 기준 주, 아니면 설정의 기준 주.
  Recurrence settle(Recurrence built) {
    final kept = [?opened, ?current];
    for (final r in kept) {
      if (_sameRule(r, built)) return r;
    }
    for (final r in kept) {
      final e = explicit(r);
      if (e.copyWith(until: null, count: null, weekStart: built.weekStart) ==
          built.copyWith(until: null, count: null)) {
        return built.copyWith(weekStart: r.weekStart);
      }
    }
    return built.copyWith(weekStart: weekStart);
  }

  /// 기준 주 말고는 같은지. [built] 의 요일 · 날은 적혀 있다.
  bool _sameRule(Recurrence r, Recurrence built) =>
      explicit(r).copyWith(weekStart: built.weekStart) == built;

  /// [rule] 이 첫 회차 전에 끝나는지.
  bool endsBeforeStart(Recurrence rule) => switch (rule.until) {
    null => false,
    final until => dayNumber(rule.normalizeStart(start)) > dayNumber(until),
  };
}

enum _End { never, until, count }

/// 반복을 직접 정하는 시트 — 간격 · 요일 · 매월의 날 · 끝.
class _CustomRecurrenceSheet extends StatefulWidget {
  const _CustomRecurrenceSheet({required this.rules, required this.now});

  final _Rules rules;
  final DateTime now;

  @override
  State<_CustomRecurrenceSheet> createState() => _CustomRecurrenceSheetState();
}

class _CustomRecurrenceSheetState extends State<_CustomRecurrenceSheet> {
  late final Recurrence _initial = _rules.explicit(
    _rules.current ?? const Recurrence(freq: RecurFreq.weekly),
  );
  late final _interval = TextEditingController(text: '${_initial.interval}');
  late final _count = TextEditingController(
    text: '${_initial.count ?? _defaultCount}',
  );
  late RecurFreq _freq = _initial.freq;
  late Set<int> _weekdays = _initial.weekdays.isEmpty
      ? {_rules.start.weekday}
      : _initial.weekdays;
  late MonthlyBy _monthly = _initial.monthly ?? _rules.monthly.first;
  late _End _end = _initial.until != null
      ? _End.until
      : _initial.count != null
      ? _End.count
      : _End.never;

  /// 고른 끝 날짜. null 이면 [_defaultUntil].
  late DateTime? _until = _initial.until;

  static const _defaultCount = 10;
  static final _lastDate = DateTime(2100, 12, 31);

  _Rules get _rules => widget.rules;

  DateTime get _untilDay => _until ?? _defaultUntil;

  /// 반복이 몇 번은 되는 때까지.
  DateTime get _defaultUntil {
    final d = _rules.start;
    return switch (_freq) {
      RecurFreq.daily => DateTime(d.year, d.month + 1, d.day),
      RecurFreq.weekly => DateTime(d.year, d.month + 3, d.day),
      RecurFreq.monthly => DateTime(d.year + 1, d.month, d.day),
      RecurFreq.yearly => DateTime(d.year + 5, d.month, d.day),
    };
  }

  @override
  void dispose() {
    _interval.dispose();
    _count.dispose();
    super.dispose();
  }

  static int? _inRange(TextEditingController c, int max) {
    final n = int.tryParse(c.text);
    return n == null || n < 1 || n > max ? null : n;
  }

  /// 지금 정한 규칙. 채우지 못한 칸이 있으면 null.
  Recurrence? get _rule {
    final interval = _inRange(_interval, _maxInterval);
    final count = _inRange(_count, _maxCount);
    if (interval == null || _end == _End.count && count == null) return null;
    return Recurrence(
      freq: _freq,
      interval: interval,
      weekdays: _freq == RecurFreq.weekly ? _weekdays : const {},
      monthly: _freq == RecurFreq.monthly ? _monthly : null,
      until: _end == _End.until ? dayOf(_untilDay) : null,
      count: _end == _End.count ? count : null,
    );
  }

  Future<void> _pickUntil() async {
    FocusScope.of(context).unfocus();
    final first = dayOf(_rules.start);
    final initial = _untilDay.isBefore(first) ? first : dayOf(_untilDay);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: initial.isAfter(_lastDate) ? initial : _lastDate,
    );
    if (picked != null && mounted) setState(() => _until = picked);
  }

  void _toggleWeekday(int weekday, bool on) {
    final next = {..._weekdays};
    on ? next.add(weekday) : next.remove(weekday);
    // 마지막 요일은 끌 수 없다.
    if (next.isNotEmpty) setState(() => _weekdays = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rule = _rule;
    final early = rule != null && _rules.endsBeforeStart(rule);
    return AppSheetScaffold(
      title: l10n.walkScheduleRepeatCustom,
      description: rule == null ? null : _rules.label(l10n, rule),
      primaryAction: AppButton.primary(
        key: const Key('repeat-done'),
        label: l10n.walkScheduleRepeatDone,
        onPressed: rule == null || early
            ? null
            : () => Navigator.of(context).pop(_rules.settle(rule)),
      ),
      children: [
        _padded(
          TextField(
            key: const Key('repeat-interval'),
            controller: _interval,
            keyboardType: TextInputType.number,
            inputFormatters: _digits(_maxInterval),
            decoration: InputDecoration(
              labelText: l10n.walkScheduleRepeatInterval,
              errorText: _inRange(_interval, _maxInterval) == null
                  ? l10n.walkScheduleRepeatIntervalRange
                  : null,
              errorMaxLines: 3,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        _chips([
          for (final freq in RecurFreq.values)
            ChoiceChip(
              label: Text(switch (freq) {
                RecurFreq.daily => l10n.walkScheduleRepeatUnitDay,
                RecurFreq.weekly => l10n.walkScheduleRepeatUnitWeek,
                RecurFreq.monthly => l10n.walkScheduleRepeatUnitMonth,
                RecurFreq.yearly => l10n.walkScheduleRepeatUnitYear,
              }),
              selected: freq == _freq,
              onSelected: (_) => setState(() => _freq = freq),
            ),
        ]),
        if (_freq == RecurFreq.weekly) ...[
          _heading(l10n.walkScheduleRepeatWeekdays),
          _chips([
            for (final day in ScheduleFormat.weekdaysFrom(_rules.weekStart))
              FilterChip(
                label: Text(
                  ScheduleFormat.weekday(l10n, day),
                  semanticsLabel: ScheduleFormat.weekdayLong(l10n, day),
                ),
                showCheckmark: false,
                selected: _weekdays.contains(day),
                onSelected: (on) => _toggleWeekday(day, on),
              ),
          ]),
        ],
        if (_freq == RecurFreq.monthly) ...[
          _heading(l10n.walkScheduleRepeatMonthDay),
          for (final by in _rules.monthly)
            AppSelectTile(
              title: Text(
                _rules.label(
                  l10n,
                  Recurrence(freq: RecurFreq.monthly, monthly: by),
                ),
              ),
              selected: by == _monthly,
              onTap: () => setState(() => _monthly = by),
            ),
        ],
        _heading(l10n.walkScheduleRepeatEnds),
        for (final end in _End.values)
          AppSelectTile(
            key: Key('repeat-end-${end.name}'),
            title: Text(switch (end) {
              _End.never => l10n.walkScheduleRepeatEndNever,
              _End.until => l10n.walkScheduleRepeatEndUntil,
              _End.count => l10n.walkScheduleRepeatEndCount,
            }),
            selected: end == _end,
            onTap: () => setState(() => _end = end),
          ),
        if (_end == _End.until)
          AppListTile(
            key: const Key('repeat-until'),
            leading: const Icon(Icons.event_outlined),
            title: Text(l10n.walkScheduleRepeatLastDay),
            subtitle: Text(
              DiaryFormat.dateWithWeekday(l10n, _untilDay, widget.now),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(_pickUntil()),
          ),
        if (early)
          Semantics(
            liveRegion: true,
            child: AppBanner(
              tone: AppBannerTone.error,
              message: l10n.walkScheduleRepeatUntilBeforeStart,
            ),
          ),
        if (_end == _End.count)
          _padded(
            TextField(
              key: const Key('repeat-count'),
              controller: _count,
              keyboardType: TextInputType.number,
              inputFormatters: _digits(_maxCount),
              decoration: InputDecoration(
                labelText: l10n.walkScheduleRepeatEndCount,
                errorText: _inRange(_count, _maxCount) == null
                    ? l10n.walkScheduleRepeatCountRange
                    : null,
                errorMaxLines: 3,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
      ],
    );
  }

  static List<TextInputFormatter> _digits(int max) => [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter('$max'.length),
  ];

  Widget _padded(Widget child) => Padding(
    padding: AppSheetScaffold.contentPadding.add(
      const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    ),
    child: child,
  );

  Widget _heading(String text) => _padded(
    Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    ),
  );

  Widget _chips(List<Widget> chips) => Padding(
    padding: AppSheetScaffold.contentPadding,
    child: Wrap(spacing: AppSpacing.sm, children: chips),
  );
}
