import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../ai_fill/ai_fill_draft.dart';
import '../../ai_fill/ai_fill_form.dart';
import '../../schedule/entity/todo_item.dart';
import '../../schedule/usecase/todo_use_case.dart';
import '../chat_model.dart';
import 'tool_input.dart';

part 'todo_form_tools.freezed.dart';

/// [TodoFormTools] 가 채운 할 일 묶음. 할 일 확인 시트를 [items] 로 연다.
@Freezed(toStringOverride: false)
class TodoFillDraft with _$TodoFillDraft implements AiFillDraft {
  @override
  final List<TodoDraft> items;

  const TodoFillDraft(this.items);

  @override
  String get formName => TodoFormTools.toolName;

  /// 제목 · 메모는 찍지 않는다.
  @override
  String toString() => 'TodoFillDraft(count: ${items.length})';
}

/// 할 일의 "AI로 채우기" 폼(`fill_todo_form`, 스펙 2026-12-06 §6) — 물어보기 도구이자 할 일 보기 입력 줄이
/// 같이 쓴다. 할 일을 쓰지 않는다 — 앱이 채운 확인 시트를 열고 넣기는 사람이 누른다.
///
/// 틀리면 `{"error": code}` — 모델이 고쳐 다시 부른다.
@lazySingleton
class TodoFormTools extends AiFillForm<TodoFillDraft> {
  const TodoFormTools();

  static const toolName = 'fill_todo_form';

  @override
  String get name => toolName;

  @override
  ToolSpec get spec => toolSpec;

  @override
  String get chatRule => rule;

  @override
  String get hint =>
      '할 일 확인 화면을 이 값으로 채웠다. 아직 넣지 않았다 — 사용자가 화면에서 확인하고 넣는다. '
      '넣었다고 말하지 말고, 채운 내용을 짧게 알린다.';

  /// 물어보기 시스템 줄. 일정(fill_event_form)과 갈래를 적는다.
  static const rule =
      '사용자가 해야 할 일 · 할 일 목록을 적어 두려 하면 fill_todo_form 으로 할 일 확인 화면을 채운다. '
      '시각이 정해진 약속은 fill_event_form. 마감은 아래 오늘 날짜 기준 YYYY-MM-DD 로 바꾸고, 말하지 '
      '않았으면 뺀다. 넣기는 사용자가 화면에서 직접 하니 넣었다고 말하지 않는다.';

  static const toolSpec = ToolSpec(
    name: toolName,
    description:
        '사용자가 해야 할 일 · 할 일 목록을 적어 두려 할 때 할 일 확인 화면을 채운다. 저장하지 않는다 — '
        '사용자가 화면에서 확인하고 넣는다. 날짜 · 시각이 정해진 약속은 fill_event_form 을 쓴다.',
    parameters: {
      'type': 'object',
      'properties': {
        'items': {
          'type': 'array',
          'description': '할 일 항목(1~$kTodoDraftMax개). 사람이 체크하기 좋은 단위로 나눈다',
          'items': {
            'type': 'object',
            'properties': {
              'title': {'type': 'string', 'description': '짧은 동사구'},
              'due_date': {
                'type': 'string',
                'description': '마감 YYYY-MM-DD(로컬 날짜). 말하지 않았으면 빼기',
              },
              'note': {'type': 'string', 'description': '덧붙일 세부. 없으면 빼기'},
            },
            'required': ['title'],
          },
        },
      },
      'required': ['items'],
    },
  );

  @override
  Future<AiFillOutcome<TodoFillDraft>> fill(Map<String, Object?> input) async {
    final items = input['items'];
    if (items is! List || items.isEmpty) {
      return const AiFillOutcome.rejected('invalid_items');
    }
    if (items.length > kTodoDraftMax) {
      return const AiFillOutcome.rejected('too_many');
    }
    final drafts = <TodoDraft>[];
    for (final item in items) {
      if (item is! Map) return const AiFillOutcome.rejected('invalid_items');
      final title = _text(item['title'], kTodoTitleMax);
      if (title.isEmpty) return const AiFillOutcome.rejected('invalid_title');
      final dueInput = item['due_date'];
      final due = dueInput == null ? null : parseToolDate(dueInput);
      if (dueInput != null && due == null) {
        return const AiFillOutcome.rejected('invalid_date');
      }
      drafts.add(
        TodoDraft(
          title: title,
          note: _text(item['note'], kTodoNoteMax),
          due: due,
        ),
      );
    }
    return AiFillOutcome.filled(TodoFillDraft(drafts), {
      'items': [
        for (final d in drafts)
          {'title': d.title, if (d.due != null) 'due_date': toolDay(d.due!)},
      ],
    });
  }

  /// 글이 아니면 빈 글. 앞뒤 공백을 빼고 [max] 자에서 자른다.
  static String _text(Object? v, int max) =>
      v is String ? clipTodoText(v.trim(), max) : '';
}
