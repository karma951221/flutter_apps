import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../transit/page/point_picker_page.dart';
import '../cubit/event_editor_cubit.dart';
import '../cubit/event_editor_state.dart';
import 'category_dot.dart';
import 'event_time_field.dart';
import 'recurrence_field.dart';
import 'reminders_field.dart';

/// 일정 작성 화면의 칸들. 위쪽 [EventEditorCubit] 을 고친다.
///
/// 글자 칸은 처음 내용으로 시작해 스스로 글자를 쥔다 — 내용을 읽은 뒤에 만든다.
class EventEditorForm extends StatefulWidget {
  const EventEditorForm({required this.state, super.key});

  final EventEditorState state;

  @override
  State<EventEditorForm> createState() => _EventEditorFormState();
}

class _EventEditorFormState extends State<EventEditorForm> {
  late final _title = TextEditingController(text: widget.state.draft.title);
  late final _place = TextEditingController(text: widget.state.draft.place);
  late final _note = TextEditingController(text: widget.state.draft.note);

  EventEditorCubit get _cubit => context.read<EventEditorCubit>();

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _findPlace() async {
    FocusScope.of(context).unfocus();
    final point = await PointPickerPage.open(context);
    if (point == null || !mounted) return;
    // 현재 위치는 이름이 없을 수 있다.
    final name = point.label.trim().isEmpty
        ? AppLocalizations.of(context).walkTransitCurrentLocation
        : point.label.trim();
    final place = name.characters.take(kEventPlaceMax).toString();
    _place.text = place;
    _cubit.pickPlace(place, lat: point.lat, lng: point.lng);
  }

  Future<void> _pickCategory() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final selected = state.categories.of(state.draft.categoryId).id;
    final picked = await showAppSheet<String>(
      context: context,
      builder: (context) => AppSheetScaffold(
        title: l10n.walkScheduleCategory,
        children: [
          for (final c in state.categories.values)
            AppSelectTile(
              leading: CategoryDot(c),
              title: Text(categoryLabel(l10n, c)),
              subtitle: c.visible
                  ? null
                  : Text(l10n.walkScheduleCategoryHidden),
              selected: c.id == selected,
              onTap: () => Navigator.of(context).pop(c.id),
            ),
        ],
      ),
    );
    if (picked != null && mounted) _cubit.setCategory(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final draft = state.draft;
    final now = getIt<Clock>().now();
    final category = state.categories.of(draft.categoryId);
    final overlaps = state.overlaps;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        _field(
          TextField(
            key: const Key('event-title'),
            controller: _title,
            autofocus: state.isNew && draft.title.isEmpty,
            maxLength: kEventTitleMax,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.walkScheduleTitle,
              counterText: '',
            ),
            onChanged: _cubit.setTitle,
          ),
        ),
        AppSwitchTile(
          title: Text(l10n.walkScheduleAllDay),
          value: draft.allDay,
          onChanged: state.ruleUnreadable ? null : _cubit.setAllDay,
        ),
        EventTimeField(
          label: l10n.walkScheduleStart,
          dateKey: const Key('event-start-date'),
          timeKey: const Key('event-start-time'),
          value: draft.start,
          allDay: draft.allDay,
          now: now,
          onChanged: state.ruleUnreadable ? null : _cubit.setStart,
        ),
        EventTimeField(
          label: l10n.walkScheduleEnd,
          dateKey: const Key('event-end-date'),
          timeKey: const Key('event-end-time'),
          value: draft.end,
          allDay: draft.allDay,
          now: now,
          error: state.endBeforeStart ? l10n.walkScheduleEndBeforeStart : null,
          onChanged: state.ruleUnreadable ? null : _cubit.setEnd,
        ),
        if (state.ruleUnreadable)
          AppBanner(
            tone: AppBannerTone.warning,
            message: l10n.walkScheduleRepeatUnreadableLocked,
          ),
        if (overlaps.isNotEmpty)
          AppBanner(
            message: l10n.walkScheduleOverlap(
              overlaps.first.content.title,
              overlaps.length - 1,
            ),
          ),
        // 띠는 아이콘보다 좁다 — 글자를 띠 옆으로 당긴다.
        ListTileTheme.merge(
          minLeadingWidth: AppSpacing.xs,
          child: AppListTile(
            leading: CategoryDot(category),
            title: Text(l10n.walkScheduleCategory),
            subtitle: Text(
              [
                categoryLabel(l10n, category),
                if (!category.visible) l10n.walkScheduleCategoryHidden,
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(_pickCategory()),
          ),
        ),
        RecurrenceField(state: state, now: now, onChanged: _cubit.setRule),
        RemindersField(
          reminders: draft.reminders,
          allDay: draft.allDay,
          onAdd: _cubit.addReminder,
          onRemove: _cubit.removeReminder,
        ),
        _field(
          TextField(
            key: const Key('event-place'),
            controller: _place,
            maxLength: kEventPlaceMax,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.walkSchedulePlace,
              counterText: '',
            ),
            onChanged: _cubit.setPlace,
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton.text(
            label: l10n.walkScheduleFindPlace,
            compact: true,
            onPressed: () => unawaited(_findPlace()),
          ),
        ),
        _field(
          TextField(
            key: const Key('event-note'),
            controller: _note,
            maxLength: kEventNoteMax,
            minLines: 3,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              labelText: l10n.walkScheduleNote,
              alignLabelWithHint: true,
            ),
            onChanged: _cubit.setNote,
          ),
        ),
      ],
    );
  }

  Widget _field(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    child: child,
  );
}
