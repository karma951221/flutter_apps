import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../schedule/entity/todo_item.dart';
import '../../schedule/usecase/todo_use_case.dart';
import '../chat_model.dart';
import 'tool_input.dart';
import 'tool_result.dart';
import 'tool_summary.dart';

/// 물어보기 모델이 할 일 확인 시트를 채우는 도구(스펙 2026-12-06 §6). 할 일을 쓰지 않는다 — 앱이
/// 채운 확인 시트를 열고 넣기는 사람이 누른다. 사용자 기록을 보내지 않으므로 [내 기록 참고]와
/// 상관없이, 임시 대화에도 싣는다.
///
/// 틀리면 `{"error": code}` — 모델이 고쳐 다시 부른다.
@lazySingleton
class TodoFormTools {
  const TodoFormTools();

  static const name = 'fill_todo_form';

  static const spec = ToolSpec(
    name: name,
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

  Future<ToolResult> run(Map<String, Object?> input) async {
    try {
      return _run(input);
    } catch (_) {
      return _error('tool_failed');
    }
  }

  ToolResult _run(Map<String, Object?> input) {
    final items = input['items'];
    if (items is! List || items.isEmpty) return _error('invalid_items');
    if (items.length > kTodoDraftMax) return _error('too_many');
    final drafts = <TodoDraft>[];
    for (final item in items) {
      if (item is! Map) return _error('invalid_items');
      final title = _text(item['title'], kTodoTitleMax);
      if (title.isEmpty) return _error('invalid_title');
      final dueInput = item['due_date'];
      final due = dueInput == null ? null : parseToolDate(dueInput);
      if (dueInput != null && due == null) return _error('invalid_date');
      drafts.add(
        TodoDraft(
          title: title,
          note: _text(item['note'], kTodoNoteMax),
          due: due,
        ),
      );
    }
    return ToolResult(
      json: jsonEncode({
        'status': 'form_ready',
        'items': [
          for (final d in drafts)
            {'title': d.title, if (d.due != null) 'due_date': toolDay(d.due!)},
        ],
        'hint':
            '할 일 확인 화면을 이 값으로 채웠다. 아직 넣지 않았다 — 사용자가 화면에서 확인하고 넣는다. '
            '넣었다고 말하지 말고, 채운 내용을 짧게 알린다.',
      }),
      summary: ToolSummary(kind: ChatToolKind.todoForm, count: drafts.length),
      todoForm: drafts,
    );
  }

  /// 글이 아니면 빈 글. 앞뒤 공백을 빼고 [max] 자에서 자른다.
  static String _text(Object? v, int max) =>
      v is String ? clipTodoText(v.trim(), max) : '';

  static ToolResult _error(String code) =>
      toolError(code, ChatToolKind.todoForm);
}
