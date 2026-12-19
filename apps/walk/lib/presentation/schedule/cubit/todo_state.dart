import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/usecase/todo_use_case.dart';

part 'todo_state.freezed.dart';

/// 일정 화면의 할 일 상태 — 월 · 일 · 목록 보기가 함께 본다.
@freezed
class TodoState with _$TodoState {
  /// 모든 할 일(순서값 순).
  @override
  final List<TodoItem> items;

  /// 묶음을 나누는 오늘(자정). 보일 때마다 다시 본다.
  @override
  final DateTime today;

  /// 한 번이라도 읽었다.
  @override
  final bool loaded;

  /// 마지막 읽기가 실패했다.
  @override
  final bool failed;

  /// 완료 묶음을 펼쳤다.
  @override
  final bool doneExpanded;

  /// 입력을 정리 · 넣는 중 — 그동안 보내기를 막는다.
  @override
  final bool submitting;

  const TodoState({
    required this.today,
    this.items = const [],
    this.loaded = false,
    this.failed = false,
    this.doneExpanded = false,
    this.submitting = false,
  });

  Map<TodoGroup, List<TodoItem>> get groups => groupTodos(items, today);

  /// 달력에서 고른 [day] 에 보일 할 일 — 오늘이면 지난 마감(남은 것)을 앞에, 그다음 그날 마감인 남은 것,
  /// 끝으로 그날 마감인 끝낸 것.
  List<TodoItem> ofDay(DateTime day) {
    final n = dayNumber(day);
    final g = groups;
    final ofDay = [
      for (final t in [...g[TodoGroup.today]!, ...g[TodoGroup.upcoming]!])
        if (dayNumber(t.due!) == n) t,
    ];
    final done = [
      for (final t in g[TodoGroup.done]!)
        if (t.due case final due? when dayNumber(due) == n) t,
    ];
    return [
      if (n == dayNumber(today)) ...g[TodoGroup.overdue]!,
      ...ofDay,
      ...done,
    ];
  }

  /// 날짜(자정) → 그날 마감인 남은 할 일 수(지난 마감 포함). 월 달력 칸이 쓴다.
  Map<DateTime, int> get openCountsByDay {
    final counts = <DateTime, int>{};
    for (final t in items) {
      if (t case TodoItem(done: false, :final due?)) {
        final day = dayOf(due);
        counts[day] = (counts[day] ?? 0) + 1;
      }
    }
    return counts;
  }
}

/// 입력창에서 보낸 글의 결과. 화면이 이것을 보고 시트 · 다이얼로그 · 스낵바를 띄운다.
@freezed
sealed class TodoSubmitOutcome with _$TodoSubmitOutcome {
  /// AI 가 나눈 항목 — 확인 시트로. 아직 쓰지 않았다.
  const factory TodoSubmitOutcome.drafts(List<TodoDraft> drafts) =
      TodoSubmitDrafts;

  /// [vendor] 로의 전송 동의를 물어야 한다. 아직 쓰지 않았다.
  const factory TodoSubmitOutcome.needsConsent(ChatVendor vendor) =
      TodoSubmitConsent;

  /// AI 를 쓰지 않아 적은 그대로 넣었다.
  const factory TodoSubmitOutcome.added() = TodoSubmitAdded;

  /// AI 정리가 실패해 적은 그대로 넣었다.
  const factory TodoSubmitOutcome.fallbackAdded() = TodoSubmitFallback;

  /// 넣지 못했다.
  const factory TodoSubmitOutcome.saveFailed() = TodoSubmitSaveFailed;
}
