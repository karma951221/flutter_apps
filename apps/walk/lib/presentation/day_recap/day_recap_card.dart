import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../domain/day_recap/day_recap_rule.dart';
import '../../domain/day_recap/day_recapper.dart';
import '../../domain/diary/entity/diary_entry.dart';
import '../../domain/life_review/life_facts.dart';
import 'day_recap_page.dart';

/// 일기 피드 맨 위 '오늘 되짚기' 카드(스펙 2026-11-24 §9).
///
/// 저녁 8시 ~ 새벽 4시이고, 되짚을 날의 일기가 아직 없고, 앱이 모은 기록(걸음 · 머문 곳 · 기상)이 있을 때만.
/// 사실은 카드가 처음 보일 때 한 번 읽는다. ✕ 로 닫으면 그날은 다시 보이지 않는다(앱을 다시 켤 때까지).
class DayRecapCard extends StatefulWidget {
  const DayRecapCard({required this.entries, super.key});

  /// 피드의 기록 — 되짚을 날의 일기가 있으면 숨는다.
  final List<DiaryEntry> entries;

  /// ✕ 로 닫은 날. 테스트가 비운다.
  @visibleForTesting
  static DateTime? dismissedDay;

  @override
  State<DayRecapCard> createState() => _DayRecapCardState();
}

class _DayRecapCardState extends State<DayRecapCard> {
  LifeFacts? _facts;
  DateTime? _loadedDay;

  DateTime get _now => getIt<Clock>().now();

  bool _wanted(DateTime day) {
    if (!getIt.isRegistered<DayRecapper>()) return false;
    if (!DayRecapRule.isCardTime(_now)) return false;
    if (DayRecapCard.dismissedDay == day) return false;
    return !widget.entries.any((e) {
      final t = e.occurredAt;
      return t.year == day.year && t.month == day.month && t.day == day.day;
    });
  }

  void _load(DateTime day) {
    if (_loadedDay == day) return;
    _loadedDay = day;
    _facts = null;
    unawaited(
      getIt<DayRecapper>().facts(day).then((facts) {
        if (mounted && _loadedDay == day) setState(() => _facts = facts);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final day = DayRecapRule.targetDay(_now);
    if (!_wanted(day)) return const SizedBox.shrink();
    _load(day);
    final facts = _facts;
    if (facts == null || !_hasActivity(facts)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final count = NumberFormat.decimalPattern(l10n.localeName);
    final places = {for (final s in facts.stays) s.place ?? s.start}.length;
    final summary = [
      if (places > 0) l10n.walkRecapCardPlaces(places),
      if (facts.totalSteps > 0)
        l10n.walkRecapSteps(count.format(facts.totalSteps)),
    ].join(' · ');
    final yesterday = DayRecapRule.isYesterday(_now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Card(
        key: const Key('day-recap-card'),
        child: AppListTile(
          leading: const Icon(Icons.nightlight_outlined),
          title: Text(
            yesterday ? l10n.walkRecapTitleYesterday : l10n.walkRecapTitleToday,
          ),
          subtitle: summary.isEmpty ? null : Text(summary),
          onTap: () => unawaited(openDayRecap(context)),
          trailing: IconButton(
            key: const Key('day-recap-card-dismiss'),
            icon: const Icon(Icons.close),
            tooltip: l10n.walkRecapCardDismiss,
            onPressed: () => setState(() => DayRecapCard.dismissedDay = day),
          ),
        ),
      ),
    );
  }

  /// 일기만 있는 날은 이미 썼으니 제외 — 걸음 · 머문 곳 · 기상 중 하나.
  static bool _hasActivity(LifeFacts f) =>
      f.stays.isNotEmpty || f.totalSteps > 0 || f.wakes.any((w) => !w.skipped);
}
