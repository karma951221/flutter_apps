import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../../domain/gift/ledger/policy/comparison.dart';
import '../../common/event_label.dart';
import '../../entry/widget/entry_link.dart';

/// 왼쪽은 늘 내가 준 것, 오른쪽은 늘 받은 것. 유형마다 한 줄, 해마다 오는 유형은 해마다 한 줄이다.
///
/// 칸 머리는 스크롤해도 남는다 — 어느 쪽이 준 것인지 늘 보여야 한다.
class ComparisonTable extends StatelessWidget {
  const ComparisonTable({required this.rows, super.key});

  /// 비어 있지 않다. 같은 유형은 이어져 있다.
  final List<ComparisonRow> rows;

  static const _narrowWidth = 360.0;

  /// 안드로이드는 1.3배를 32비트 소수로 넘겨 1.3 보다 조금 작다(1.29999995).
  static const _largeText = 1.29;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // 세 칸이면 금액이 들어갈 자리가 모자란다.
    final isStacked =
        MediaQuery.textScalerOf(context).scale(1) >= _largeText ||
        MediaQuery.sizeOf(context).width < _narrowWidth;
    return Column(
      children: [
        DefaultTextStyle.merge(
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          child: _line(
            isStacked: isStacked,
            given: Text(l10n.walkGiveColumnGiven),
            received: Text(l10n.walkGiveColumnReceived),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            // 마지막 줄이 떠 있는 버튼에 가리지 않게.
            padding: const EdgeInsets.only(bottom: AppSpacing.xl * 3),
            itemCount: rows.length + 1,
            itemBuilder: (context, index) => index == rows.length
                ? AppFootnote(l10n.walkGiveEntryHint)
                : _row(l10n, theme, index, isStacked: isStacked),
          ),
        ),
      ],
    );
  }

  Widget _row(
    AppLocalizations l10n,
    ThemeData theme,
    int index, {
    required bool isStacked,
  }) {
    final row = rows[index];
    final showsType = index == 0 || rows[index - 1].type.id != row.type.id;
    final label = Wrap(
      spacing: AppSpacing.sm,
      children: [
        if (showsType)
          Text(row.type.label(l10n), style: theme.textTheme.titleSmall),
        if (row.year case final year?)
          Text(
            '$year',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
    return _line(
      isStacked: isStacked,
      // 옆에 둘 때는 첫 기록과 높이를 맞춘다.
      label: isStacked ? label : _Cell(child: label),
      given: _side(l10n.walkGiveColumnGiven, row.given),
      received: _side(l10n.walkGiveColumnReceived, row.received),
    );
  }

  /// [title] 은 화면 낭독기에 어느 쪽인지 알린다.
  Widget _side(String title, List<GiftEntry> entries) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: title,
    child: entries.isEmpty
        ? const _Cell(child: Text('–'))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final entry in entries) EntryLink(entry: entry)],
          ),
  );

  static Widget _line({
    required bool isStacked,
    required Widget given,
    required Widget received,
    Widget? label,
  }) {
    final sides = [
      Expanded(flex: 3, child: given),
      Expanded(flex: 3, child: received),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: isStacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?label,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: sides,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Expanded(flex: 2, child: label ?? const SizedBox.shrink()),
                ...sides,
              ],
            ),
    );
  }
}

/// 누를 수 없는 칸. [EntryLink] 와 높이가 같다.
class _Cell extends StatelessWidget {
  const _Cell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: child,
    ),
  );
}
