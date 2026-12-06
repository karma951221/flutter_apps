import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/chat/chat_vendor.dart';
import '../../../domain/schedule/entity/todo_item.dart';
import '../../../domain/schedule/usecase/todo_use_case.dart';

part 'todo_state.freezed.dart';

/// 할 일 보기의 상태.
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
