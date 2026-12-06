import 'package:characters/characters.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../ai_fill/ai_fill_draft.dart';
import '../../ai_fill/ai_fill_form.dart';
import '../../chat/chat_model.dart';
import '../entity/alarm.dart';
import '../one_shot_draft.dart';
import '../upcoming_triggers.dart';

part 'alarm_form_tools.freezed.dart';

/// [AlarmFormTools] 가 채운 새 알람 내용 — 시각(또는 "몇 분 뒤") · 반복 요일 · 라벨.
///
/// 시각은 [hour] · [minute] 와 [afterMinutes] 중 하나만 있다. 알람음 · 울림 세부는 채우지 않는다(작성
/// 화면의 기본값이나 지금 고른 값을 그대로 둔다). 울릴 날짜는 화면을 여는 순간 [applyTo] 가 정한다 —
/// 물어보기 칩을 늦게 눌러도 지난 시각으로 열리지 않게.
@Freezed(toStringOverride: false)
class AlarmFillDraft with _$AlarmFillDraft implements AiFillDraft {
  /// 벽시계 시. [afterMinutes] 면 null.
  @override
  final int? hour;

  /// 벽시계 분. [afterMinutes] 면 null.
  @override
  final int? minute;

  /// "지금부터 N분 뒤" 한 번 알람. 시각을 주었으면 null.
  @override
  final int? afterMinutes;

  /// 반복 요일. 비면 한 번 알람.
  @override
  final Set<Weekday> repeat;

  /// 빈 글이면 라벨을 말하지 않았다.
  @override
  final String label;

  const AlarmFillDraft({
    this.hour,
    this.minute,
    this.afterMinutes,
    this.repeat = const {},
    this.label = '',
  });

  @override
  String get formName => AlarmFormTools.toolName;

  bool get isOneShot => repeat.isEmpty;

  /// [base] 에 이 초안의 시각 · 반복 · 라벨을 얹는다. 라벨을 말하지 않았으면 [base] 의 것을 둔다.
  /// 한 번 알람이면 [now] 뒤 처음 오는 그 시각(또는 N분 뒤)을 울릴 시각으로 정한다.
  Alarm applyTo(Alarm base, DateTime now) {
    final DateTime? oneShotAt;
    final int h, m;
    if (afterMinutes case final after?) {
      oneShotAt = OneShotDraft(offset: Duration(minutes: after)).ringAt(now);
      (h, m) = (oneShotAt.hour, oneShotAt.minute);
    } else {
      (h, m) = (hour ?? base.hour, minute ?? base.minute);
      oneShotAt = repeat.isEmpty ? nextOccurrence(h, m, now) : null;
    }
    return base.copyWith(
      hour: h,
      minute: m,
      repeat: afterMinutes == null ? repeat : const {},
      oneShotAt: oneShotAt,
      label: label.isEmpty ? base.label : label,
      skippedAt: null,
    );
  }

  /// 라벨은 찍지 않는다.
  @override
  String toString() =>
      'AlarmFillDraft(repeat: ${repeat.length}, relative: ${afterMinutes != null})';
}

/// 알람의 "AI로 채우기" 폼(`fill_alarm_form`) — 물어보기 도구이자 새 알람 작성 화면 안 진입이 같이 쓴다.
/// 알람을 저장하지 않는다 — 앱이 채운 새 알람 화면을 열고 저장은 사람이 누른다. 지금 알람 목록을 읽지
/// 않으므로 [내 기록 참고]와 상관없이, 임시 대화에도 싣는다(목록 읽기는 `list_alarms`).
///
/// 모델은 시각 `HH:mm` 또는 몇 분 뒤 · 요일 이름 · 라벨만 준다. 범위 · 요일 값 검증과 라벨 자르기는
/// 여기서 한다. 틀리면 `{"error": code}` — 모델이 고쳐 다시 부른다.
@lazySingleton
class AlarmFormTools extends AiFillForm<AlarmFillDraft> {
  const AlarmFormTools();

  static const toolName = 'fill_alarm_form';

  /// 알람 편집 화면의 제목 칸 길이와 같다.
  static const labelMax = 30;

  /// "N분 뒤" 의 상한 — 한 번 알람 "얼마 뒤" 의 상한([oneShotMaxOffset])과 같다.
  static final maxAfterMinutes = oneShotMaxOffset.inMinutes;

  @override
  String get name => toolName;

  @override
  ToolSpec get spec => toolSpec;

  @override
  String get chatRule => rule;

  @override
  String get hint =>
      '새 알람 작성 화면을 이 값으로 채웠다. 아직 저장되지 않았다 — 사용자가 화면에서 확인하고 '
      '저장한다. 저장했다고 말하지 말고, 채운 시각 · 요일을 짧게 알린다.';

  /// 물어보기 시스템 줄. 지금 알람을 묻기만 하면 읽기 도구, 약속 · 일정은 일정 도구로 가른다.
  static const rule =
      '사용자가 알람 · 기상 시각을 새로 맞춰 달라고 하면 fill_alarm_form 으로 새 알람 작성 화면을 '
      '채운다(지금 알람이 어떤지 묻기만 하면 list_alarms, 약속 · 일정을 적어 두려 하면 '
      'fill_event_form). 시각은 24시간 HH:mm, "30분 뒤" 처럼 말하면 after_minutes. 저장은 사용자가 '
      '화면에서 직접 하니 저장했다고 말하지 않는다.';

  static final toolSpec = ToolSpec(
    name: toolName,
    description:
        '사용자가 새 알람을 맞추려 할 때 새 알람 작성 화면을 채운다. 저장하지 않는다 — 사용자가 '
        '화면에서 확인하고 저장한다. time 과 after_minutes 중 하나만 준다. 반복을 말하지 않았으면 '
        'days 를 빼서 한 번 알람으로.',
    parameters: {
      'type': 'object',
      'properties': {
        'time': {'type': 'string', 'description': 'HH:mm (24시간, 현지 시각)'},
        'after_minutes': {
          'type': 'integer',
          'description': '지금부터 몇 분 뒤 울리는 한 번 알람(1..$maxAfterMinutes). time 과 같이 주지 않는다',
        },
        'days': {
          'type': 'array',
          'items': {
            'type': 'string',
            'enum': [for (final d in Weekday.values) d.name],
          },
          'description': '반복 요일. 평일 = mon..fri, 주말 = sat, sun, 매일 = 일곱 개. 한 번이면 빼기',
        },
        'label': {'type': 'string', 'description': '알람 이름(짧게, 예: 출근). 말하지 않았으면 빼기'},
      },
      'required': <String>[],
    },
  );

  @override
  Future<AiFillOutcome<AlarmFillDraft>> fill(Map<String, Object?> input) async {
    final timeInput = input['time'];
    final afterInput = input['after_minutes'];
    if ((timeInput == null) == (afterInput == null)) {
      return const AiFillOutcome.rejected('invalid_time');
    }

    final repeat = <Weekday>{};
    final daysInput = input['days'];
    if (daysInput != null) {
      if (daysInput is! List) return const AiFillOutcome.rejected('invalid_days');
      for (final d in daysInput) {
        final day = d is String ? Weekday.values.asNameMap()[d.trim().toLowerCase()] : null;
        if (day == null) return const AiFillOutcome.rejected('invalid_days');
        repeat.add(day);
      }
    }

    final label = clipLabel(input['label']);
    final AlarmFillDraft draft;
    if (afterInput != null) {
      final after = _minutes(afterInput);
      if (after == null) return const AiFillOutcome.rejected('invalid_time');
      // "N분 뒤" 는 한 번 알람이다 — 요일과 같이 오면 모델이 고쳐 부르게 한다.
      if (repeat.isNotEmpty) return const AiFillOutcome.rejected('invalid_days');
      draft = AlarmFillDraft(afterMinutes: after, label: label);
    } else {
      final time = _parseTime(timeInput);
      if (time == null) return const AiFillOutcome.rejected('invalid_time');
      draft = AlarmFillDraft(hour: time.$1, minute: time.$2, repeat: repeat, label: label);
    }
    return AiFillOutcome.filled(draft, {
      'alarm': {
        if (draft.hour != null) 'time': '${_two(draft.hour!)}:${_two(draft.minute!)}',
        if (draft.afterMinutes != null) 'after_minutes': draft.afterMinutes,
        'days': [
          for (final d in Weekday.values)
            if (draft.repeat.contains(d)) d.name,
        ],
        'one_shot': draft.isOneShot,
        if (label.isNotEmpty) 'label': label,
      },
    });
  }

  /// 앞뒤 공백을 뺀 글, [labelMax] 자(grapheme)에서 자른다. 글이 아니면 빈 글 — 화면 안 진입이
  /// 실패했을 때 적은 글을 제목 칸에 넣을 때도 쓴다.
  static String clipLabel(Object? v) {
    if (v is! String) return '';
    final chars = v.trim().characters;
    return chars.length > labelMax ? chars.take(labelMax).string : chars.string;
  }

  static final _timePattern = RegExp(r'^(\d{1,2}):(\d{2})$');

  /// `HH:mm`(시 한 자리 허용) → (시, 분). 틀리면 null.
  static (int, int)? _parseTime(Object? v) {
    if (v is! String) return null;
    final m = _timePattern.firstMatch(v.trim());
    if (m == null) return null;
    final h = int.parse(m[1]!), mi = int.parse(m[2]!);
    if (h > 23 || mi > 59) return null;
    return (h, mi);
  }

  /// 1 이상 [maxAfterMinutes] 이하의 정수. 틀리면 null.
  static int? _minutes(Object? v) {
    final int n;
    if (v is int) {
      n = v;
    } else if (v is double && v.isFinite && v == v.truncateToDouble()) {
      n = v.toInt();
    } else {
      return null;
    }
    return n < 1 || n > maxAfterMinutes ? null : n;
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}
