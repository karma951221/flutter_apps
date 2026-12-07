import 'package:characters/characters.dart';
import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../ai_fill/ai_fill_draft.dart';
import '../../ai_fill/ai_fill_form.dart';
import '../../chat/chat_model.dart';
import '../../chat/tool/tool_input.dart';
import '../draft/draft_tags.dart';
import '../entity/tag_name.dart';
import '../repository/diary_preferences.dart';

part 'diary_form_tools.freezed.dart';

/// [DiaryFormTools] 가 채운 일기 작성 내용. 새 기록 작성 화면을 이 값으로 연다.
/// 스토리는 담지 않는다 — 올릴 때 AI 스토리 고르기(또는 기본 스토리)가 맡는다.
@Freezed(toStringOverride: false)
class DiaryFillDraft with _$DiaryFillDraft implements AiFillDraft {
  /// 일기 글.
  @override
  final String body;

  /// 정규화된 해시태그(해시태그 자동 달기를 껐으면 빈 목록).
  @override
  final List<String> tags;

  /// 기록 시각. null 이면 지금.
  @override
  final DateTime? occurredAt;

  /// 장소 이름(직접 입력과 같다 — 좌표 없음). null 이면 지금 위치.
  @override
  final String? placeName;

  const DiaryFillDraft({
    required this.body,
    this.tags = const [],
    this.occurredAt,
    this.placeName,
  });

  @override
  String get formName => DiaryFormTools.toolName;

  /// 글 · 태그 · 장소는 찍지 않는다.
  @override
  String toString() =>
      'DiaryFillDraft(tags: ${tags.length}, timed: ${occurredAt != null})';
}

/// 일기의 "AI로 채우기" 폼(`fill_diary_form`) — 물어보기 도구이자 작성 화면 안 진입이 같이 쓴다.
/// 일기를 쓰지 않는다 — 앱이 채운 작성 화면을 열고 올리기는 사람이 누른다.
///
/// 모델은 사용자가 말한 것만으로 글을 쓰고, **지난 일기는 보내지 않는다**(이 도구는 받은 값만 채운다).
/// 검증 · 계산은 여기서: 글 길이 자르기 · 태그 정규화(최대 [DraftTags.max], 일기 설정의 해시태그 자동 달기를
/// 껐으면 버린다) · 날짜 · 시각(미래는 거절, 날짜만이면 그날 정오, 시각만이면 오늘).
@lazySingleton
class DiaryFormTools extends AiFillForm<DiaryFillDraft> {
  DiaryFormTools(this._prefs, this._clock);

  final DiaryPreferences _prefs;
  final Clock _clock;

  static const toolName = 'fill_diary_form';

  /// 글 상한(자). 일기 글은 길 수 있지만 도구 한 번에 받는 양은 이만큼.
  static const bodyMax = 3000;

  /// 장소 이름 상한(자).
  static const placeMax = 60;

  @override
  String get name => toolName;

  @override
  ToolSpec get spec => toolSpec;

  @override
  String get chatRule => rule;

  @override
  String get hint =>
      '일기 작성 화면을 이 값으로 채웠다. 아직 올리지 않았다 — 사용자가 화면에서 확인하고 '
      '올린다. 올렸다고 말하지 말고, 채운 내용을 짧게 알린다.';

  /// 물어보기 시스템 줄. 일정(fill_event_form)과 갈래를 적는다.
  static const rule =
      '사용자가 오늘 · 지난 일 · 기분을 일기로 남기려 하면("일기 써 줘", "일기에 적어 둬") '
      'fill_diary_form 으로 일기 작성 화면을 채운다. 앞으로의 약속은 fill_event_form 이다. '
      '글은 사용자가 말한 것만으로 1인칭 일기로 쓰고 지어내지 않는다. 저장은 사용자가 화면에서 '
      '직접 하니 올렸다고 말하지 않는다.';

  static const toolSpec = ToolSpec(
    name: toolName,
    description:
        '사용자가 있었던 일 · 느낌을 일기로 적어 두려 할 때 일기 작성 화면을 채운다. 저장하지 않는다 — '
        '사용자가 화면에서 확인하고 올린다. body 는 사용자가 말한 내용만으로 쓴 1인칭 일기 글(사람 · '
        '장소 · 감정을 지어내지 않는다, 해시태그는 body 에 넣지 않는다). 날짜 · 시각은 지난 일을 '
        '말했을 때만, 오늘 기준으로 바꿔 넘긴다.',
    parameters: {
      'type': 'object',
      'properties': {
        'body': {'type': 'string', 'description': '일기 글(1인칭)'},
        'tags': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': '글에 맞는 해시태그 2~4개(# 없이, 띄어쓰기 없는 짧은 낱말)',
        },
        'date': {
          'type': 'string',
          'description': '기록 날짜 YYYY-MM-DD(지난 날을 말했을 때만, 미래 불가)',
        },
        'time': {
          'type': 'string',
          'description': '기록 시각 HH:mm(24시간, 말했을 때만)',
        },
        'place': {'type': 'string', 'description': '장소 이름(말했을 때만)'},
      },
      'required': ['body'],
    },
  );

  @override
  Future<AiFillOutcome<DiaryFillDraft>> fill(Map<String, Object?> input) async {
    final body = _text(input['body'], bodyMax);
    if (body.isEmpty) return _error('invalid_body');

    final dateInput = input['date'];
    final timeInput = input['time'];
    DateTime? day;
    if (dateInput != null) {
      day = parseToolDate(dateInput);
      if (day == null) return _error('invalid_date');
    }
    (int, int)? time;
    if (timeInput != null) {
      time = _parseTime(timeInput);
      if (time == null) return _error('invalid_time');
    }
    final now = _clock.now();
    DateTime? occurredAt;
    if (day != null || time != null) {
      final base = day ?? DateTime(now.year, now.month, now.day);
      final (h, m) = time ?? (12, 0);
      occurredAt = DateTime(base.year, base.month, base.day, h, m);
      final isToday =
          base.year == now.year &&
          base.month == now.month &&
          base.day == now.day;
      // 오늘 날짜만 주면 지금 시각 그대로다.
      if (time == null && isToday) occurredAt = null;
      if (occurredAt != null && occurredAt.isAfter(now)) {
        return _error('future_time');
      }
    }

    final tags = _prefs.draftAutoTags ? tagsOf(input['tags']) : <String>[];
    final place = _text(input['place'], placeMax);

    final draft = DiaryFillDraft(
      body: body,
      tags: tags,
      occurredAt: occurredAt,
      placeName: place.isEmpty ? null : place,
    );
    return AiFillOutcome.filled(draft, {
      'diary': {
        'length': body.characters.length,
        'tags': tags,
        if (occurredAt != null) 'date': toolDay(occurredAt),
        if (occurredAt != null) 'time': toolTime(occurredAt),
      },
    });
  }

  /// 모델이 준 태그 목록 → `TagName.normalize` · 중복 제거 · 최대 [DraftTags.max]. 목록이 아니면 빈 목록.
  static List<String> tagsOf(Object? raw) {
    if (raw is! List) return const [];
    final tags = <String>[];
    for (final item in raw) {
      if (item is! String) continue;
      final name = TagName.normalize(item);
      if (name == null || tags.contains(name)) continue;
      tags.add(name);
      if (tags.length == DraftTags.max) break;
    }
    return tags;
  }

  /// 적은 글을 일기 글 길이로 — 화면 안 진입이 실패했을 때 글 칸에 넣는다.
  static String clipBody(String text) => _text(text, bodyMax);

  static final _timePattern = RegExp(r'^(\d{1,2}):(\d{2})$');

  static (int, int)? _parseTime(Object? v) {
    if (v is! String) return null;
    final m = _timePattern.firstMatch(v.trim());
    if (m == null) return null;
    final h = int.parse(m[1]!), mi = int.parse(m[2]!);
    if (h > 23 || mi > 59) return null;
    return (h, mi);
  }

  static String _text(Object? v, int max) {
    if (v is! String) return '';
    final chars = v.trim().characters;
    return chars.length > max ? chars.take(max).string : chars.string;
  }

  static AiFillOutcome<DiaryFillDraft> _error(String code) =>
      AiFillOutcome.rejected(code);
}
