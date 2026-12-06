import 'package:freezed_annotation/freezed_annotation.dart';

part 'todo_item.freezed.dart';

/// 할 일 제목의 글자 제한.
const kTodoTitleMax = 100;

/// 할 일 메모의 글자 제한.
const kTodoNoteMax = 2000;

/// AI 정리 · 물어보기 도구가 한 번에 주는 할 일 수의 상한.
const kTodoDraftMax = 20;

/// 할 일 하나(스펙 2026-12-06). 날짜 · 시각이 정해진 일정과 달리 "뭘 해야겠다" 를 적어 둔다.
///
/// [due] 는 마감 날짜(자정 로컬, 선택). [doneAt] 이 있으면 끝낸 것. [sort] 는 같은 묶음 안의 순서.
@freezed
class TodoItem with _$TodoItem {
  @override
  final String id;
  @override
  final String title;
  @override
  final String note;
  @override
  final DateTime? due;
  @override
  final DateTime? doneAt;
  @override
  final int sort;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  const TodoItem({
    required this.id,
    required this.title,
    required this.note,
    required this.due,
    required this.doneAt,
    required this.sort,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get done => doneAt != null;
}

/// 아직 저장하지 않은 할 일 — 확인 시트 · AI 정리 · 물어보기 도구가 주고받는다.
@freezed
class TodoDraft with _$TodoDraft {
  @override
  final String title;
  @override
  final String note;
  @override
  final DateTime? due;

  const TodoDraft({required this.title, this.note = '', this.due});
}
