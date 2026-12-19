import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../ai_action/ai_action.dart';
import '../../ai_fill/ai_fill_form.dart';
import '../../chat/chat_model.dart';
import '../../chat/tool/tool_input.dart';
import '../ai_fill/alarm_form_tools.dart';
import '../entity/alarm.dart';
import '../entity/alarm_pause.dart';
import '../usecase/alarm_use_case.dart';

/// 알람 AI 모드 도구 — 읽기 · 만들기 · 고치기(켬 · 끔 · 다음 건너뛰기 포함) · 지우기(스펙 2026-12-18 §4).
///
/// 만들기는 "AI로 채우기"(`fill_alarm_form`)와 같은 검증([AlarmFormTools.fill])을 거쳐 새 알람 기본값
/// ([Alarm.draft], 알람음 아침 차임) 위에 바로 저장한다. 저장 · 켬 · 끔은 [AlarmUseCase] 가 예약까지 맞춘다.
/// 지우기는 확인을 받는다.
@lazySingleton
class AlarmActions extends AiActionGroup {
  AlarmActions(this._alarms, this._form, this._clock);

  final AlarmUseCase _alarms;
  final AlarmFormTools _form;
  final Clock _clock;

  @override
  String get rule =>
      '알람: 알람을 보거나 찾을 때는 alarm_list. 새 알람 · 기상 시각은 alarm_create 로 바로 맞춘다(작성 '
      '화면을 열지 않는다). 시각 · 요일 · 이름 바꾸기, 켜기 · 끄기, 다음 한 번 건너뛰기는 alarm_list 로 '
      'alarm_id 를 찾고 alarm_update, 지우기는 alarm_delete(사용자가 화면에서 확인해야 지워진다). '
      '"이번 주말 알람 다 쉬어" 처럼 기간 동안 모든 알람을 쉬려면 alarm_pause(끝내려면 clear 참). '
      '약속 · 일정은 event_create.';

  @override
  late final List<AiAction> actions = [
    _AlarmList(this),
    _AlarmCreate(this),
    _AlarmUpdate(this),
    _AlarmDelete(this),
    _AlarmPause(this),
  ];

  static const listName = 'alarm_list';
  static const createName = 'alarm_create';
  static const updateName = 'alarm_update';
  static const deleteName = 'alarm_delete';
  static const pauseName = 'alarm_pause';

  /// 쉬는 기간 최대 날 수.
  static const maxPauseDays = 90;

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _time(Alarm a) => '${_two(a.hour)}:${_two(a.minute)}';

  static List<String> _days(Set<Weekday> days) => [
    for (final d in Weekday.values)
      if (days.contains(d)) d.name,
  ];

  static Map<String, Object?> _echo(Alarm a, DateTime? next) => {
    'alarm_id': a.id,
    'time': _time(a),
    'days': _days(a.repeat),
    if (a.label.trim().isNotEmpty) 'label': a.label,
    'enabled': a.enabled,
    if (next != null) 'next': next.toIso8601String().substring(0, 16),
    if (a.skippedAt != null) 'skip_next': true,
  };

  Future<DateTime?> _next(int id) async {
    try {
      return (await _alarms.nextRings())[id];
    } on Object {
      return null;
    }
  }

  static int? _id(Object? v) => switch (v) {
    final int n => n,
    final double d when d.isFinite && d == d.truncateToDouble() => d.toInt(),
    final String s => int.tryParse(s.trim()),
    _ => null,
  };

  /// 같은 알람으로 보이는가(되돌리기 전에 그사이 바뀌었는지 본다). 예약 시각 · 건너뛰기는 저장 때 다시
  /// 맞춰지므로 정의만 본다.
  static bool _same(Alarm a, Alarm b) =>
      a.hour == b.hour &&
      a.minute == b.minute &&
      a.label == b.label &&
      a.enabled == b.enabled &&
      a.repeat.length == b.repeat.length &&
      a.repeat.containsAll(b.repeat) &&
      (a.skippedAt == null) == (b.skippedAt == null);

  /// [before] 그대로 되돌린다. 저장은 늘 켜므로 꺼져 있었으면 다시 끈다.
  Future<bool> _restore(Alarm before, Alarm after) async {
    final current = await _alarms.find(before.id);
    if (current == null || !_same(current, after)) return false;
    await _alarms.save(before);
    if (!before.enabled) await _alarms.toggle(before.id, enabled: false);
    if (before.skippedAt == null && after.skippedAt != null) {
      await _alarms.unskip(before.id);
    }
    return true;
  }
}

class _AlarmList extends AiAction {
  const _AlarmList(this._g);

  final AlarmActions _g;

  @override
  String get name => AlarmActions.listName;

  @override
  bool get readOnly => true;

  @override
  ToolSpec get spec => const ToolSpec(
    name: AlarmActions.listName,
    description:
        '알람 목록을 읽는다 — alarm_id · 시각 · 반복 요일(비면 한 번) · 이름 · 켜짐 · 다음 울림 · 다음 한 번 '
        '건너뜀. 결과의 alarm_id 로 고치거나 지운다.',
    parameters: {'type': 'object', 'properties': {}},
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final list = await _g._alarms.list();
    final next = await _g._alarms.nextRings();
    return AiActionOutcome.done({
      'alarms': [for (final a in list) AlarmActions._echo(a, next[a.id])],
    });
  }
}

class _AlarmCreate extends AiAction {
  const _AlarmCreate(this._g);

  final AlarmActions _g;

  @override
  String get name => AlarmActions.createName;

  @override
  ToolSpec get spec => ToolSpec(
    name: AlarmActions.createName,
    description:
        '새 알람을 바로 맞춘다(사용자는 결과 카드에서 되돌릴 수 있다). time 과 after_minutes 중 하나만 준다. '
        '반복을 말하지 않았으면 days 를 빼서 한 번 알람으로.',
    parameters: AlarmFormTools.toolSpec.parameters,
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final filled = await _g._form.fill(input);
    final AlarmFillDraft draft;
    switch (filled) {
      case AiFillRejected(:final code):
        return AiActionOutcome.rejected(code);
      case AiFillFilled(draft: final d):
        draft = d;
    }
    final saved = await _g._alarms.save(
      draft.applyTo(Alarm.draft(), _g._clock.now()),
    );
    final next = await _g._next(saved.id);
    return AiActionOutcome.done(
      AlarmActions._echo(saved, next),
      receipt: AiActionReceipt(
        area: AiActionArea.alarm,
        verb: AiActionVerb.created,
        title: saved.label,
        when: next,
        undo: () async {
          final current = await _g._alarms.find(saved.id);
          if (current == null || !AlarmActions._same(current, saved)) {
            return false;
          }
          await _g._alarms.delete(saved.id);
          return true;
        },
      ),
    );
  }
}

class _AlarmUpdate extends AiAction {
  const _AlarmUpdate(this._g);

  final AlarmActions _g;

  @override
  String get name => AlarmActions.updateName;

  @override
  ToolSpec get spec => ToolSpec(
    name: AlarmActions.updateName,
    description:
        '알람 하나를 고친다. 준 값만 바꾼다 — 시각 · 반복 요일(빈 배열이면 한 번 알람) · 이름 · 켜기/끄기 · '
        '다음 한 번 건너뛰기(반복 알람만). 바로 저장한다.',
    parameters: {
      'type': 'object',
      'properties': {
        'alarm_id': {
          'type': 'integer',
          'description': 'alarm_list 가 준 alarm_id',
        },
        'time': {'type': 'string', 'description': 'HH:mm (24시간)'},
        'days': {
          'type': 'array',
          'items': {
            'type': 'string',
            'enum': [for (final d in Weekday.values) d.name],
          },
          'description': '새 반복 요일. 한 번 알람으로 바꾸려면 빈 배열',
        },
        'label': {'type': 'string', 'description': '새 이름(빈 글이면 지운다)'},
        'enabled': {'type': 'boolean', 'description': '켜기(참) · 끄기(거짓)'},
        'skip_next': {
          'type': 'boolean',
          'description': '다음 한 번 건너뛰기(참) · 건너뛰기 취소(거짓). 반복 알람만',
        },
      },
      'required': ['alarm_id'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final id = AlarmActions._id(input['alarm_id']);
    final before = id == null ? null : await _g._alarms.find(id);
    if (before == null) return const AiActionOutcome.rejected('not_found');

    // 시각 · 요일 · 이름 — fill_alarm_form 과 같은 검증을 빌린다(빠진 값은 지금 값으로).
    final timeInput = input['time'];
    final daysInput = input['days'];
    final labelInput = input['label'];
    var defined = before;
    if (timeInput != null || daysInput != null || labelInput != null) {
      final filled = await _g._form.fill({
        'time': timeInput ?? AlarmActions._time(before),
        'days': daysInput ?? AlarmActions._days(before.repeat),
        'label': ?labelInput,
      });
      switch (filled) {
        case AiFillRejected(:final code):
          return AiActionOutcome.rejected(code);
        case AiFillFilled(:final draft):
          defined = before.copyWith(
            hour: draft.hour!,
            minute: draft.minute!,
            repeat: draft.repeat,
            label: labelInput is String ? draft.label : before.label,
            // 저장이 한 번 알람의 다음 울릴 시각을 다시 정한다.
            oneShotAt: null,
          );
      }
    }
    final enabledInput = input['enabled'];
    final skipInput = input['skip_next'];
    if ((enabledInput != null && enabledInput is! bool) ||
        (skipInput != null && skipInput is! bool)) {
      return const AiActionOutcome.rejected('invalid_value');
    }
    final enabled = enabledInput as bool?;
    final skip = skipInput as bool?;
    if (skip == true && defined.isOneShot) {
      return const AiActionOutcome.rejected('skip_needs_repeat');
    }

    final definitionChanged = !AlarmActions._same(
      defined.copyWith(enabled: before.enabled, skippedAt: before.skippedAt),
      before,
    );
    final enableChanged = enabled != null && enabled != before.enabled;
    final skipChanged = skip != null && skip != (before.skippedAt != null);
    if (!definitionChanged && !enableChanged && !skipChanged) {
      return const AiActionOutcome.rejected('no_change');
    }

    var after = before;
    if (definitionChanged) after = await _g._alarms.save(defined);
    if (enabled == false && after.enabled) {
      after = await _g._alarms.toggle(before.id, enabled: false) ?? after;
    } else if (enabled == true && !after.enabled) {
      after = await _g._alarms.toggle(before.id, enabled: true) ?? after;
    }
    if (skip == true && after.skippedAt == null && after.enabled) {
      after = await _g._alarms.skipNext(before.id) ?? after;
    } else if (skip == false && after.skippedAt != null) {
      after = await _g._alarms.unskip(before.id) ?? after;
    }

    final next = await _g._next(before.id);
    final verb = definitionChanged
        ? AiActionVerb.updated
        : enableChanged
        ? (enabled ? AiActionVerb.turnedOn : AiActionVerb.turnedOff)
        : (skip! ? AiActionVerb.skipped : AiActionVerb.updated);
    final saved = after;
    return AiActionOutcome.done(
      AlarmActions._echo(saved, next),
      receipt: AiActionReceipt(
        area: AiActionArea.alarm,
        verb: verb,
        title: saved.label,
        when: saved.enabled ? next : null,
        undo: () => _g._restore(before, saved),
      ),
    );
  }
}

class _AlarmDelete extends AiAction {
  const _AlarmDelete(this._g);

  final AlarmActions _g;

  @override
  String get name => AlarmActions.deleteName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: AlarmActions.deleteName,
    description:
        '알람을 지운다. 사용자가 화면의 확인 카드에서 [지우기]를 눌러야 지워진다 — 결과가 '
        'declined_by_user 면 지우지 않은 것이다.',
    parameters: {
      'type': 'object',
      'properties': {
        'alarm_id': {
          'type': 'integer',
          'description': 'alarm_list 가 준 alarm_id',
        },
      },
      'required': ['alarm_id'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final id = AlarmActions._id(input['alarm_id']);
    final alarm = id == null ? null : await _g._alarms.find(id);
    if (alarm == null) return const AiActionOutcome.rejected('not_found');
    final title = alarm.label.trim().isEmpty
        ? AlarmActions._time(alarm)
        : '${AlarmActions._time(alarm)} ${alarm.label}';
    return AiActionOutcome.confirm(
      AiActionPreview(
        area: AiActionArea.alarm,
        verb: AiActionVerb.deleted,
        titles: [title],
        count: 1,
      ),
      () async {
        final deleted = await _g._alarms.delete(alarm.id);
        if (deleted == null) return const AiActionOutcome.rejected('not_found');
        return AiActionOutcome.done(
          {'deleted': AlarmActions._echo(alarm, null)},
          receipt: AiActionReceipt(
            area: AiActionArea.alarm,
            verb: AiActionVerb.deleted,
            title: title,
            undo: () async {
              await _g._alarms.restore(deleted);
              return true;
            },
          ),
        );
      },
    );
  }
}

class _AlarmPause extends AiAction {
  const _AlarmPause(this._g);

  final AlarmActions _g;

  @override
  String get name => AlarmActions.pauseName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: AlarmActions.pauseName,
    description:
        '모든 알람을 쉬는 기간을 정한다(from ~ to, 날짜 포함, 최대 ${AlarmActions.maxPauseDays}일). 그 날짜엔 '
        '어떤 알람도 울리지 않고 스위치는 그대로다. clear 가 참이면 쉬는 기간을 끝낸다. 바로 저장한다.',
    parameters: {
      'type': 'object',
      'properties': {
        'from': {'type': 'string', 'description': '시작 날 YYYY-MM-DD(오늘 이후)'},
        'to': {'type': 'string', 'description': '끝 날 YYYY-MM-DD(포함)'},
        'clear': {'type': 'boolean', 'description': '쉬는 기간을 끝낸다'},
      },
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final before = await _g._alarms.pause();
    final AlarmPause? next;
    if (input['clear'] == true) {
      if (before == null) return const AiActionOutcome.rejected('no_change');
      next = null;
    } else {
      final range = toolRange(input, maxDays: AlarmActions.maxPauseDays);
      if (range == null || range.clamped) {
        return const AiActionOutcome.rejected('invalid_range');
      }
      final now = _g._clock.now();
      final today = DateTime(now.year, now.month, now.day);
      if (range.to.isBefore(today)) {
        return const AiActionOutcome.rejected('past_range');
      }
      next = AlarmPause(
        from: range.from.isBefore(today) ? today : range.from,
        until: range.to,
      );
      if (next == before) return const AiActionOutcome.rejected('no_change');
    }
    await _g._alarms.setPause(next);
    final shown = next ?? before!;
    return AiActionOutcome.done(
      {
        'paused': next == null
            ? null
            : {'from': toolDay(next.from), 'to': toolDay(next.until)},
      },
      receipt: AiActionReceipt(
        area: AiActionArea.alarm,
        verb: next == null ? AiActionVerb.resumed : AiActionVerb.paused,
        title: '${toolDay(shown.from)} ~ ${toolDay(shown.until)}',
        undo: () async {
          if (await _g._alarms.pause() != next) return false;
          await _g._alarms.setPause(before);
          return true;
        },
      ),
    );
  }
}
