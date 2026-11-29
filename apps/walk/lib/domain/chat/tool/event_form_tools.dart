import 'dart:convert';

import 'package:characters/characters.dart';
import 'package:injectable/injectable.dart';

import '../../schedule/entity/event_category.dart';
import '../../schedule/entity/schedule_event.dart';
import '../../schedule/entity/wall_clock.dart';
import '../../schedule/repository/schedule_preferences.dart';
import '../../schedule/usecase/new_event_start.dart';
import '../../schedule/usecase/schedule_use_case.dart';
import '../chat_model.dart';
import 'tool_input.dart';
import 'tool_result.dart';
import 'tool_summary.dart';

/// 물어보기 모델이 일정 작성 화면을 채우는 도구. 일정을 쓰지 않는다 — 앱이 채운 작성 화면을 열고
/// 저장은 사람이 누른다. 사용자 기록을 보내지 않으므로(분류 이름 목록도 보내지 않는다) [내 기록 참고]와
/// 상관없이, 임시 대화에도 싣는다.
///
/// 모델은 정해진 값(날짜 · 벽시계 시각 · 분)만 주고, 검증 · 계산(끝 기본값 · 자정 넘김 · 기본 알림 ·
/// 분류 맞추기)은 여기서 한다. 틀리면 `{"error": code}` — 모델이 고쳐 다시 부른다.
@lazySingleton
class EventFormTools {
  EventFormTools(this._schedule, this._prefs);

  final ScheduleUseCase _schedule;
  final SchedulePreferences _prefs;

  static const name = 'fill_event_form';

  /// 여러 날 일정이 걸칠 수 있는 최대 일수(양 끝 포함).
  static const maxDays = 366;

  static const _date = {'type': 'string', 'description': 'YYYY-MM-DD (로컬 날짜)'};
  static const _time = {'type': 'string', 'description': 'HH:mm (24시간, 현지 시각)'};

  static const spec = ToolSpec(
    name: name,
    description:
        '사용자가 앞으로의 약속 · 일정을 적어 두려 할 때 일정 작성 화면을 채운다. 저장하지 않는다 — '
        '사용자가 화면에서 확인하고 저장한다. 날짜는 오늘 기준으로 바꿔 넘긴다. 시각을 모르면 start 를 '
        '빼거나 all_day 를 참으로(종일). end 가 없으면 1시간.',
    parameters: {
      'type': 'object',
      'properties': {
        'title': {'type': 'string', 'description': '일정 제목(짧게)'},
        'date': _date,
        'start': _time,
        'end': _time,
        'all_day': {'type': 'boolean', 'description': '종일 일정'},
        'end_date': {
          'type': 'string',
          'description': '여러 날 일정의 끝 날짜 YYYY-MM-DD. 종일이면 마지막 날(포함)',
        },
        'place': {'type': 'string', 'description': '장소 이름'},
        'note': {'type': 'string', 'description': '메모'},
        'reminder_minutes': {
          'type': 'integer',
          'description': '알림: 몇 분 전(종일은 1440 = 하루 전, 0 = 당일). 말하지 않았으면 빼기',
        },
        'category': {
          'type': 'string',
          'description': '사용자가 말한 분류 이름. 말하지 않았으면 빼기',
        },
      },
      'required': ['title', 'date'],
    },
  );

  Future<ToolResult> run(Map<String, Object?> input) async {
    try {
      return await _run(input);
    } catch (_) {
      return _error('tool_failed');
    }
  }

  Future<ToolResult> _run(Map<String, Object?> input) async {
    final title = _text(input['title'], kEventTitleMax);
    if (title.isEmpty) return _error('invalid_title');
    final day = parseToolDate(input['date']);
    if (day == null) return _error('invalid_date');
    DateTime? endDay;
    if (input['end_date'] != null) {
      endDay = parseToolDate(input['end_date']);
      if (endDay == null) return _error('invalid_date');
    }
    final allDay = input['all_day'] == true || input['start'] == null;

    final DateTime start;
    final DateTime end;
    if (allDay) {
      start = day;
      end = endDay ?? day;
      if (end.isBefore(start)) return _error('invalid_range');
    } else {
      final startTime = _parseTime(input['start']);
      if (startTime == null) return _error('invalid_time');
      start = DateTime(
        day.year,
        day.month,
        day.day,
        startTime.$1,
        startTime.$2,
      );
      final endTime = input['end'] == null ? null : _parseTime(input['end']);
      if (input['end'] != null && endTime == null) {
        return _error('invalid_time');
      }
      if (endTime == null) {
        // 작성 화면의 기본 길이(1시간) — 끝 날짜만 주면 그날 같은 시각까지. 끝 날짜가 시작 날과
        // 같으면 끝 날짜가 없는 것과 같다(같은 시각까지면 길이 0 이라 거절된다).
        end = endDay == null || dayNumber(endDay) == dayNumber(day)
            ? newEventContent(start, reminder: null).end
            : DateTime(
                endDay.year,
                endDay.month,
                endDay.day,
                start.hour,
                start.minute,
              );
      } else {
        final base = endDay ?? day;
        final sameDay = DateTime(
          base.year,
          base.month,
          base.day,
          endTime.$1,
          endTime.$2,
        );
        // 끝 날짜 없이 끝이 시작보다 이르면 자정을 넘긴 것이다.
        end = endDay == null && sameDay.isBefore(start)
            ? DateTime(
                base.year,
                base.month,
                base.day + 1,
                endTime.$1,
                endTime.$2,
              )
            : sameDay;
      }
      if (!end.isAfter(start)) return _error('invalid_range');
    }
    if (dayNumber(end) - dayNumber(start) + 1 > maxDays) {
      return _error('invalid_range');
    }

    final reminderInput = input['reminder_minutes'];
    final List<int> reminders;
    if (reminderInput == null) {
      final fallback = allDay
          ? _prefs.defaultAllDayReminder
          : _prefs.defaultTimedReminder;
      reminders = [?fallback];
    } else {
      final minutes = _minutes(reminderInput);
      if (minutes == null) return _error('invalid_reminder');
      reminders = [
        allDay
            ? minutes ~/ Duration.minutesPerDay * Duration.minutesPerDay
            : minutes,
      ];
    }

    final categoryName = input['category'];
    final wanted = categoryName is String ? categoryName.trim() : '';
    final categoryId = wanted.isEmpty ? null : await _matchCategory(wanted);

    final content = EventContent(
      categoryId: categoryId ?? kDefaultCategoryId,
      title: title,
      note: _text(input['note'], kEventNoteMax),
      place: _text(input['place'], kEventPlaceMax),
      allDay: allDay,
      start: start,
      end: end,
      reminders: reminders,
    );
    return ToolResult(
      json: jsonEncode({
        'status': 'form_ready',
        'event': {
          'title': title,
          'date': toolDay(start),
          'all_day': allDay,
          if (!allDay) 'start': toolTime(start),
          'end_date': toolDay(end),
          if (!allDay) 'end': toolTime(end),
          'reminder_minutes': reminders.firstOrNull,
        },
        if (wanted.isNotEmpty) 'category_matched': categoryId != null,
        'hint':
            '일정 작성 화면을 이 값으로 채웠다. 아직 저장되지 않았다 — 사용자가 화면에서 확인하고 '
            '저장한다. 저장했다고 말하지 말고, 채운 내용을 짧게 알린다.',
      }),
      summary: const ToolSummary(kind: ChatToolKind.eventForm, count: 1),
      eventForm: content,
    );
  }

  /// 이름이 같은 분류(대소문자 · 앞뒤 공백 무시, 숨긴 분류 포함)의 id. 없거나 읽지 못하면 null.
  Future<String?> _matchCategory(String wanted) async {
    final List<EventCategory> categories;
    try {
      categories = await _schedule.categories();
    } catch (_) {
      return null;
    }
    final key = wanted.toLowerCase();
    for (final c in categories) {
      if (c.name.trim().toLowerCase() == key) return c.id;
    }
    return null;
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

  /// 0 이상 [kMaxReminderMinutes] 이하의 정수. 틀리면 null.
  static int? _minutes(Object? v) {
    final int n;
    if (v is int) {
      n = v;
    } else if (v is double && v == v.truncateToDouble() && v.isFinite) {
      n = v.toInt();
    } else {
      return null;
    }
    return n < 0 || n > kMaxReminderMinutes ? null : n;
  }

  /// 앞뒤 공백을 뺀 글, [max] 자(grapheme)에서 자른다. 글이 아니면 빈 글.
  static String _text(Object? v, int max) {
    if (v is! String) return '';
    final chars = v.trim().characters;
    return chars.length > max ? chars.take(max).string : chars.string;
  }

  static ToolResult _error(String code) =>
      toolError(code, ChatToolKind.eventForm);
}
