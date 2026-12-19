import 'package:characters/characters.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../ai_action/ai_action.dart';
import '../../ai_fill/ai_fill_form.dart';
import '../../chat/chat_model.dart';
import '../../chat/tool/event_form_tools.dart';
import '../../chat/tool/tool_input.dart';
import '../entity/occurrence.dart';
import '../entity/schedule_event.dart';
import '../entity/wall_clock.dart';
import '../usecase/new_event_start.dart';
import '../usecase/schedule_use_case.dart';
import '../usecase/series_edit.dart';

/// 일정 AI 모드 도구 — 읽기 · 만들기 · 바꾸기 · 지우기(스펙 2026-12-18 §4).
///
/// 만들기는 "AI로 채우기"(`fill_event_form`)와 같은 검증([EventFormTools.fill])을 거쳐 바로 저장한다.
/// 반복 일정은 회차 하나(`this`)를 바로 고치고, 이후 모두 · 모두는 확인을 받는다. 지우기는 늘 확인을 받는다.
@lazySingleton
class EventActions extends AiActionGroup {
  EventActions(this._schedule, this._form, this._clock, this._ids);

  final ScheduleUseCase _schedule;
  final EventFormTools _form;
  final Clock _clock;
  final IdGenerator _ids;

  @override
  String get rule =>
      '일정: 일정을 보거나 찾을 때는 event_list. 새 약속은 event_create 로 바로 넣는다(작성 화면을 열지 '
      '않는다). 옮기기 · 고치기는 먼저 event_list 로 event_id 와 date 를 찾고 event_update, 지우기는 '
      'event_delete(사용자가 화면에서 확인해야 지워진다). 반복 일정은 사용자가 말하지 않으면 그 회차만'
      '(scope "this").';

  @override
  late final List<AiAction> actions = [
    _EventList(this),
    _EventCreate(this),
    _EventUpdate(this),
    _EventDelete(this),
  ];

  static const listName = 'event_list';
  static const createName = 'event_create';
  static const updateName = 'event_update';
  static const deleteName = 'event_delete';

  /// 한 번에 읽는 최대 날 수 · 항목 수.
  static const maxListDays = 62;
  static const maxListItems = 60;

  static const _date = {'type': 'string', 'description': 'YYYY-MM-DD (로컬 날짜)'};
  static const _time = {'type': 'string', 'description': 'HH:mm (24시간, 현지 시각)'};
  static const _ref = {
    'event_id': {'type': 'string', 'description': 'event_list 가 준 event_id'},
    'date': {
      'type': 'string',
      'description': '고를 회차의 날짜 YYYY-MM-DD(event_list 의 date). 반복 일정이면 꼭 넣는다',
    },
  };
  static const _scope = {
    'type': 'string',
    'enum': ['this', 'following', 'all'],
    'description': '반복 일정에서 고칠 범위: 이 회차만 · 이후 모두 · 모두. 말하지 않았으면 this',
  };

  /// [eventId] 의 [day] 회차(반복 일정) 또는 일정 자체. 없으면 null.
  Future<({ScheduleEvent event, Occurrence? occurrence})?> _find(
    Object? eventId,
    Object? dateInput,
  ) async {
    if (eventId is! String || eventId.isEmpty) return null;
    final event = await _schedule.event(eventId);
    if (event == null || event.deletedAt != null) return null;
    if (event.rule == null) return (event: event, occurrence: null);
    final day = parseToolDate(dateInput);
    if (day == null) return null;
    final occurrence = await _schedule.occurrence(eventId, day);
    if (occurrence == null) return null;
    return (event: event, occurrence: occurrence);
  }

  static EditScope? _scopeOf(Object? v) => switch (v) {
    null || 'this' => EditScope.thisOne,
    'following' => EditScope.following,
    'all' => EditScope.all,
    _ => null,
  };

  static Map<String, Object?> _echo(
    String id,
    DateTime day,
    EventContent c,
  ) => {
    'event_id': id,
    'date': toolDay(day),
    'title': c.title,
    'all_day': c.allDay,
    'start': c.allDay
        ? toolDay(c.start)
        : '${toolDay(c.start)} ${toolTime(c.start)}',
    'end': c.allDay ? toolDay(c.end) : '${toolDay(c.end)} ${toolTime(c.end)}',
    if (c.place.isNotEmpty) 'place': c.place,
  };
}

class _EventList extends AiAction {
  const _EventList(this._g);

  final EventActions _g;

  @override
  String get name => EventActions.listName;

  @override
  bool get readOnly => true;

  @override
  ToolSpec get spec => const ToolSpec(
    name: EventActions.listName,
    description:
        '일정을 읽는다. 기간(from~to, 양 끝 포함, 최대 ${EventActions.maxListDays}일) 안의 회차를 시작 순으로. '
        'query 를 주면 제목 · 장소 · 메모에서 찾는다. 결과의 event_id · date 로 고치거나 지운다.',
    parameters: {
      'type': 'object',
      'properties': {
        'from': EventActions._date,
        'to': EventActions._date,
        'query': {'type': 'string', 'description': '찾을 말. 없으면 빼기'},
      },
      'required': ['from', 'to'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final range = toolRange(input, maxDays: EventActions.maxListDays);
    if (range == null) return const AiActionOutcome.rejected('invalid_range');
    final query = input['query'];
    final List<Occurrence> found;
    if (query is String && query.trim().isNotEmpty) {
      final from = dayNumber(range.from), to = dayNumber(range.to);
      found = [
        for (final o in await _g._schedule.search(query.trim()))
          if (dayNumber(o.occurrenceDay) >= from &&
              dayNumber(o.occurrenceDay) <= to)
            o,
      ];
    } else {
      // [from, to) 날짜 범위 — 끝 날을 넣으려면 다음 날 자정까지.
      found = await _g._schedule.occurrences(range.from, addDays(range.to, 1));
    }
    found.sort((a, b) => a.content.start.compareTo(b.content.start));
    final shown = found.take(EventActions.maxListItems);
    return AiActionOutcome.done({
      'events': [
        for (final o in shown)
          {
            ...EventActions._echo(o.eventId, o.occurrenceDay, o.content),
            if (o.repeats) 'repeats': true,
          },
      ],
      if (found.length > EventActions.maxListItems) 'truncated': true,
      ...range.clampJson,
    });
  }
}

class _EventCreate extends AiAction {
  const _EventCreate(this._g);

  final EventActions _g;

  @override
  String get name => EventActions.createName;

  @override
  ToolSpec get spec => ToolSpec(
    name: EventActions.createName,
    description:
        '새 일정을 바로 저장한다(사용자는 결과 카드에서 되돌릴 수 있다). 날짜는 오늘 기준으로 바꿔 넘긴다. '
        '시각을 모르면 start 를 빼거나 all_day 를 참으로(종일). end 가 없으면 1시간.',
    parameters: EventFormTools.toolSpec.parameters,
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final filled = await _g._form.fill(input);
    final EventContent content;
    switch (filled) {
      case AiFillRejected(:final code):
        return AiActionOutcome.rejected(code);
      case AiFillFilled(:final draft):
        content = draft.content;
    }
    final now = _g._clock.now();
    final id = _g._ids.newId();
    await _g._schedule.saveEvent(
      ScheduleEvent(id: id, content: content, createdAt: now, updatedAt: now),
    );
    final saved = (await _g._schedule.event(id))?.content ?? content;
    return AiActionOutcome.done(
      EventActions._echo(id, dayOf(saved.start), saved),
      receipt: AiActionReceipt(
        area: AiActionArea.event,
        verb: AiActionVerb.created,
        title: saved.title,
        when: saved.start,
        allDay: saved.allDay,
        undo: () async {
          final now = await _g._schedule.event(id);
          if (now == null || now.deletedAt != null) return false;
          await _g._schedule.trashEvent(id);
          await _g._schedule.deletePermanently(id);
          return true;
        },
      ),
    );
  }
}

class _EventUpdate extends AiAction {
  const _EventUpdate(this._g);

  final EventActions _g;

  @override
  String get name => EventActions.updateName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: EventActions.updateName,
    description:
        '일정을 고친다(옮기기 포함). 준 값만 바꾸고 나머지는 그대로. new_date 만 주면 같은 시각으로 날짜를 '
        '옮기고, start 만 주면 길이를 유지한다. 바로 저장하고, 반복 일정의 이후 모두 · 모두는 사용자 확인 뒤 '
        '저장한다.',
    parameters: {
      'type': 'object',
      'properties': {
        ...EventActions._ref,
        'new_date': {
          'type': 'string',
          'description': '옮길 날짜 YYYY-MM-DD. 날짜를 바꾸지 않으면 빼기',
        },
        'start': EventActions._time,
        'end': EventActions._time,
        'all_day': {
          'type': 'boolean',
          'description': '종일로 바꾸기(참) · 시각 일정으로(거짓)',
        },
        'title': {'type': 'string', 'description': '새 제목'},
        'place': {'type': 'string', 'description': '새 장소(빈 글이면 지운다)'},
        'note': {'type': 'string', 'description': '새 메모(빈 글이면 지운다)'},
        'scope': EventActions._scope,
      },
      'required': ['event_id'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final scope = EventActions._scopeOf(input['scope']);
    if (scope == null) return const AiActionOutcome.rejected('invalid_scope');
    final found = await _g._find(input['event_id'], input['date']);
    if (found == null) return const AiActionOutcome.rejected('not_found');
    final (:event, :occurrence) = found;
    final base = occurrence?.content ?? event.content;
    final patched = patchEventContent(base, input);
    if (patched is! EventContent) {
      return AiActionOutcome.rejected(patched as String);
    }
    final edited = patched;
    if (edited == base) return const AiActionOutcome.rejected('no_change');
    final moved = edited.start != base.start || edited.end != base.end;
    AiActionReceipt receipt(Future<bool> Function() undo) => AiActionReceipt(
      area: AiActionArea.event,
      verb: moved ? AiActionVerb.moved : AiActionVerb.updated,
      title: edited.title,
      when: edited.start,
      previousWhen: moved ? base.start : null,
      allDay: edited.allDay,
      undo: undo,
    );

    if (occurrence == null) {
      final now = _g._clock.now();
      await _g._schedule.saveEvent(
        event.copyWith(content: edited, updatedAt: now),
      );
      final saved = (await _g._schedule.event(event.id))?.content ?? edited;
      return AiActionOutcome.done(
        EventActions._echo(event.id, dayOf(saved.start), saved),
        receipt: receipt(() async {
          final current = await _g._schedule.event(event.id);
          // 그사이 다른 곳에서 고쳤으면 덮지 않는다.
          if (current == null ||
              current.deletedAt != null ||
              current.content != saved) {
            return false;
          }
          await _g._schedule.saveEvent(
            event.copyWith(updatedAt: _g._clock.now()),
          );
          return true;
        }),
      );
    }

    Future<AiActionOutcome> apply() async {
      final applied = await _g._schedule.editOccurrence(
        OccurrenceEdit(
          eventId: event.id,
          occurrenceDay: occurrence.occurrenceDay,
          opened: base,
          edited: edited,
          openedRule: event.rule,
          editedRule: event.rule,
          scope: scope,
          newId: _g._ids.newId(),
        ),
        confirmed: (overrides: 1 << 30, cancelled: 1 << 30),
      );
      if (applied == null || applied.applied.scopeUnavailable) {
        return const AiActionOutcome.rejected('scope_unavailable');
      }
      return AiActionOutcome.done({
        ...EventActions._echo(event.id, dayOf(edited.start), edited),
        'scope': input['scope'] ?? 'this',
      }, receipt: receipt(() => _g._schedule.undo(applied)));
    }

    if (scope == EditScope.thisOne) return apply();
    return AiActionOutcome.confirm(
      AiActionPreview(
        area: AiActionArea.event,
        verb: moved ? AiActionVerb.moved : AiActionVerb.updated,
        titles: [base.title],
        count: 1,
        series: true,
      ),
      apply,
    );
  }
}

class _EventDelete extends AiAction {
  const _EventDelete(this._g);

  final EventActions _g;

  @override
  String get name => EventActions.deleteName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: EventActions.deleteName,
    description:
        '일정을 지운다. 사용자가 화면의 확인 카드에서 [지우기]를 눌러야 지워진다 — 결과가 '
        'declined_by_user 면 지우지 않은 것이다.',
    parameters: {
      'type': 'object',
      'properties': {...EventActions._ref, 'scope': EventActions._scope},
      'required': ['event_id'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final scope = EventActions._scopeOf(input['scope']);
    if (scope == null) return const AiActionOutcome.rejected('invalid_scope');
    final found = await _g._find(input['event_id'], input['date']);
    if (found == null) return const AiActionOutcome.rejected('not_found');
    final (:event, :occurrence) = found;
    final content = occurrence?.content ?? event.content;
    AiActionReceipt receipt(Future<bool> Function() undo) => AiActionReceipt(
      area: AiActionArea.event,
      verb: AiActionVerb.deleted,
      title: content.title,
      when: content.start,
      allDay: content.allDay,
      undo: undo,
    );
    final echo = {
      'event_id': event.id,
      'title': content.title,
      if (occurrence != null) 'scope': input['scope'] ?? 'this',
    };

    Future<AiActionOutcome> apply() async {
      if (occurrence == null) {
        await _g._schedule.trashEvent(event.id);
        return AiActionOutcome.done(
          echo,
          receipt: receipt(() async {
            await _g._schedule.restoreEvent(event.id);
            return true;
          }),
        );
      }
      final applied = await _g._schedule.deleteOccurrence(
        event.id,
        occurrence.occurrenceDay,
        scope,
      );
      if (applied == null || applied.applied.scopeUnavailable) {
        return const AiActionOutcome.rejected('scope_unavailable');
      }
      return AiActionOutcome.done(
        echo,
        receipt: receipt(() => _g._schedule.undo(applied)),
      );
    }

    return AiActionOutcome.confirm(
      AiActionPreview(
        area: AiActionArea.event,
        verb: AiActionVerb.deleted,
        titles: [content.title],
        count: 1,
        series: occurrence != null && scope != EditScope.thisOne,
      ),
      apply,
    );
  }
}

/// [base] 에 모델이 준 바꿀 값([input])을 얹는다. 틀리면 오류 코드(String).
///
/// - `new_date` 만: 같은 시각 · 같은 길이로 그 날짜로.
/// - `start` 만: 길이를 유지한다. `end` 가 시작보다 이르면 자정을 넘긴 것이다.
/// - `all_day` 참: 그날(또는 new_date)부터 같은 날 수. 거짓(종일 → 시각): `start` 가 있어야 한다.
/// - `title` 은 비면 그대로, `place` · `note` 는 빈 글이면 지운다.
Object patchEventContent(EventContent base, Map<String, Object?> input) {
  final dateInput = input['new_date'];
  final day = dateInput == null ? null : parseToolDate(dateInput);
  if (dateInput != null && day == null) return 'invalid_date';
  final allDayInput = input['all_day'];
  if (allDayInput != null && allDayInput is! bool) return 'invalid_all_day';
  final allDay = (allDayInput as bool?) ?? base.allDay;
  final startInput = input['start'], endInput = input['end'];
  final startTime = startInput == null ? null : _parseTime(startInput);
  final endTime = endInput == null ? null : _parseTime(endInput);
  if ((startInput != null && startTime == null) ||
      (endInput != null && endTime == null)) {
    return 'invalid_time';
  }

  final DateTime start;
  final DateTime end;
  final startDay = day ?? dayOf(base.start);
  if (allDay) {
    final span = base.allDay ? dayNumber(base.end) - dayNumber(base.start) : 0;
    start = startDay;
    end = addDays(startDay, span);
  } else {
    final (int, int)? time =
        startTime ??
        (base.allDay ? null : (base.start.hour, base.start.minute));
    if (time == null) return 'start_required';
    start = DateTime(
      startDay.year,
      startDay.month,
      startDay.day,
      time.$1,
      time.$2,
    );
    if (endTime != null) {
      final sameDay = DateTime(
        startDay.year,
        startDay.month,
        startDay.day,
        endTime.$1,
        endTime.$2,
      );
      end = sameDay.isAfter(start)
          ? sameDay
          : DateTime(
              startDay.year,
              startDay.month,
              startDay.day + 1,
              endTime.$1,
              endTime.$2,
            );
    } else if (base.allDay) {
      end = newEventContent(start, reminder: null).end;
    } else {
      end = addWall(start, wallDifference(base.end, base.start));
    }
    if (!end.isAfter(start)) return 'invalid_range';
  }

  String text(String key, String current, int max, {required bool clearable}) {
    final v = input[key];
    if (v is! String) return current;
    final chars = v.trim().characters;
    final clipped = chars.length > max ? chars.take(max).string : chars.string;
    if (clipped.isEmpty && !clearable) return current;
    return clipped;
  }

  final place = text('place', base.place, kEventPlaceMax, clearable: true);
  final placeChanged = place != base.place;
  return base.copyWith(
    allDay: allDay,
    start: start,
    end: end,
    title: text('title', base.title, kEventTitleMax, clearable: false),
    place: place,
    // 장소 이름이 바뀌면 지도 좌표는 옛 장소 것이라 버린다.
    lat: placeChanged ? null : base.lat,
    lng: placeChanged ? null : base.lng,
    note: text('note', base.note, kEventNoteMax, clearable: true),
    // 시각 일정 → 종일이면 알림을 날 단위로 내린다(종일 알림은 하루 단위다).
    reminders: allDay && !base.allDay
        ? [
            for (final m in base.reminders)
              m ~/ Duration.minutesPerDay * Duration.minutesPerDay,
          ]
        : base.reminders,
  );
}

final _timePattern = RegExp(r'^(\d{1,2}):(\d{2})$');

(int, int)? _parseTime(Object? v) {
  if (v is! String) return null;
  final m = _timePattern.firstMatch(v.trim());
  if (m == null) return null;
  final h = int.parse(m[1]!), mi = int.parse(m[2]!);
  if (h > 23 || mi > 59) return null;
  return (h, mi);
}
