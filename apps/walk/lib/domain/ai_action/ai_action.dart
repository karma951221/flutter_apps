import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../chat/chat_model.dart';
import '../chat/tool/tool_input.dart';
import '../chat/tool/tool_result.dart';
import '../chat/tool/tool_summary.dart';

part 'ai_action.freezed.dart';

/// AI 모드가 바꾼 것이 어느 기능 것인가. 결과 카드의 아이콘 · 문구를 고른다.
enum AiActionArea { event, todo, alarm, diary, walk, settings, gift }

/// 무엇을 했나. 결과 · 확인 카드의 동사.
enum AiActionVerb {
  created,
  updated,
  moved,
  deleted,
  completed,
  reopened,
  turnedOn,
  turnedOff,
  skipped,
  paused,
  resumed,

  /// 주고받기: 준 것 · 받은 것을 적었다.
  given,
  received,
}

/// AI 모드가 저장한 것 하나 — 결과 카드 한 장. [undo] 가 있으면 [되돌리기]를 보인다.
///
/// 제목은 화면에만 쓴다. toString 은 내용(제목 · 시각)을 찍지 않는다.
@Freezed(toStringOverride: false)
class AiActionReceipt with _$AiActionReceipt {
  @override
  final AiActionArea area;
  @override
  final AiActionVerb verb;

  /// 대표 항목의 제목. 여러 개면 첫 것([count] 가 개수).
  @override
  final String title;
  @override
  final int count;

  /// 바뀐 뒤 시각(일정 · 할 일 마감). 없으면 null.
  @override
  final DateTime? when;

  /// 옮기기 전 시각 — 카드가 "14:00 → 15:00" 으로 보인다.
  @override
  final DateTime? previousWhen;

  /// [when] 이 날짜만인가(종일 일정 · 할 일 마감).
  @override
  final bool allDay;

  /// 되돌린다. 그사이 다른 곳에서 바뀌어 되돌릴 수 없으면 false. null 이면 되돌릴 수 없다.
  @override
  final Future<bool> Function()? undo;

  const AiActionReceipt({
    required this.area,
    required this.verb,
    required this.title,
    this.count = 1,
    this.when,
    this.previousWhen,
    this.allDay = false,
    this.undo,
  });

  @override
  String toString() =>
      'AiActionReceipt(${area.name}.${verb.name}, count: $count, '
      'undo: ${undo != null})';
}

/// 확인이 필요한 일(지우기 · 반복 일정 여러 회차) — 확인 카드에 보일 것.
@Freezed(toStringOverride: false)
class AiActionPreview with _$AiActionPreview {
  @override
  final AiActionArea area;
  @override
  final AiActionVerb verb;

  /// 보일 제목들(앞 몇 개). 전체 수는 [count].
  @override
  final List<String> titles;
  @override
  final int count;

  /// 반복 일정에서 여러 회차에 걸치는가(이후 모두 · 모두).
  @override
  final bool series;

  const AiActionPreview({
    required this.area,
    required this.verb,
    required this.titles,
    required this.count,
    this.series = false,
  });

  @override
  String toString() =>
      'AiActionPreview(${area.name}.${verb.name}, count: $count, '
      'series: $series)';
}

/// [AiAction.perform] 의 결과.
@Freezed(toStringOverride: false)
sealed class AiActionOutcome with _$AiActionOutcome {
  const AiActionOutcome._();

  /// 했다(읽기면 읽은 것). [echo] 는 모델에 돌려줄 값. 저장했으면 [receipt] 가 결과 카드다.
  const factory AiActionOutcome.done(
    Map<String, Object?> echo, {
    AiActionReceipt? receipt,
  }) = AiActionDone;

  /// 사용자가 확인해야 한다 — 확인하면 [apply] 를 부른다(결과는 done · rejected).
  const factory AiActionOutcome.confirm(
    AiActionPreview preview,
    Future<AiActionOutcome> Function() apply,
  ) = AiActionNeedsConfirm;

  /// 값이 틀렸거나 할 수 없다 — 모델에 `{"error": code}` 로 돌려준다.
  const factory AiActionOutcome.rejected(String code) = AiActionRejected;

  @override
  String toString() => switch (this) {
    AiActionDone(:final receipt) => 'AiActionOutcome.done($receipt)',
    AiActionNeedsConfirm(:final preview) => 'AiActionOutcome.confirm($preview)',
    AiActionRejected(:final code) => 'AiActionOutcome.rejected($code)',
  };
}

/// AI 모드에서 모델이 부르는 앱 조작 도구 하나(스펙 2026-12-18 §6).
///
/// 모델은 값만 주고 검증 · 계산 · 저장은 [perform] 이 한다. 쓰는 도구는 저장까지 하고 되돌리기를
/// [AiActionReceipt.undo] 로 남긴다. 지우기처럼 되돌리기 어려운 것은 [AiActionOutcome.confirm] 으로
/// 사용자 확인을 먼저 받는다.
abstract class AiAction {
  const AiAction();

  /// 도구 이름 — `<기능>_<동사>` 꼴(`event_list`, `todo_create`).
  String get name;

  ToolSpec get spec;

  /// 읽기만 하는가. 읽기는 다른 읽기와 함께(병렬) 돌고, 쓰기는 호출 순서대로 하나씩 돈다.
  bool get readOnly => false;

  /// 던져도 된다 — 세션이 `tool_failed` 로 바꾼다.
  Future<AiActionOutcome> perform(Map<String, Object?> input);
}

/// 기능 하나의 도구 묶음과 그 묶음의 시스템 줄.
abstract class AiActionGroup {
  const AiActionGroup();

  /// 시스템 프롬프트에 넣는 규칙 — 언제 어느 도구를 부르나.
  String get rule;

  List<AiAction> get actions;
}

/// 저장한 뒤 모델에 돌려주는 안내.
const aiActionSavedHint =
    '저장했다. 화면에 바로 보이고, 사용자는 결과 카드에서 되돌릴 수 있다. 한 일을 짧게 알린다.';

/// 사용자가 확인 카드에서 취소했다.
const aiActionDeclinedJson = '{"status":"declined_by_user"}';

/// [outcome](확인이 아닌 것)을 모델에 돌려줄 결과로.
ToolResult aiActionToolResult(AiActionOutcome outcome) => switch (outcome) {
  AiActionDone(:final echo, :final receipt) => ToolResult(
    json: jsonEncode({
      if (receipt != null) 'status': 'saved',
      ...echo,
      if (receipt != null) 'hint': aiActionSavedHint,
    }),
    summary: const ToolSummary(kind: ChatToolKind.appAction, count: 1),
  ),
  AiActionRejected(:final code) => toolError(code, ChatToolKind.appAction),
  // 확인은 세션이 사용자에게 묻고 apply 의 결과를 돌려준다 — 여기 오면 잘못 부른 것.
  AiActionNeedsConfirm() => toolError('tool_failed', ChatToolKind.appAction),
};
