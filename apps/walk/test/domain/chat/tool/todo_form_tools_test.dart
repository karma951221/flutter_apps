import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/tool/todo_form_tools.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';

void main() {
  const tools = TodoFormTools();

  Future<String?> errorOf(Map<String, Object?> input) async {
    final r = await tools.run(input);
    if (!r.isError) return null;
    return (jsonDecode(r.json) as Map)['error'] as String;
  }

  test('항목을 다듬어 TodoFillDraft 로, 모델에는 제목 · 마감만', () async {
    final r = await tools.run({
      'items': [
        {'title': '  우유 사기 ', 'note': ' 2개 '},
        {'title': '보고서 쓰기', 'due_date': '2026-12-07'},
      ],
    });
    expect(r.isError, isFalse);
    expect(
      r.fill,
      TodoFillDraft([
        const TodoDraft(title: '우유 사기', note: '2개'),
        TodoDraft(title: '보고서 쓰기', due: DateTime(2026, 12, 7)),
      ]),
    );
    expect(r.fill!.formName, 'fill_todo_form');
    expect(r.summary, const ToolSummary(kind: ChatToolKind.fillForm, count: 1));
    final json = jsonDecode(r.json) as Map;
    expect(json['status'], 'form_ready');
    expect(r.json, isNot(contains('2개')));
    expect(r.toString(), isNot(contains('우유')));
    expect(r.fill.toString(), isNot(contains('우유')));
  });

  test('제목은 100자에서 자른다', () async {
    final r = await tools.run({
      'items': [
        {'title': '가' * 120},
      ],
    });
    expect((r.fill! as TodoFillDraft).items.single.title, '가' * kTodoTitleMax);
  });

  test('틀리면 오류 코드', () async {
    expect(await errorOf({}), 'invalid_items');
    expect(await errorOf({'items': []}), 'invalid_items');
    expect(await errorOf({'items': 'a'}), 'invalid_items');
    expect(
      await errorOf({
        'items': ['a'],
      }),
      'invalid_items',
    );
    expect(
      await errorOf({
        'items': [
          {'title': '  '},
        ],
      }),
      'invalid_title',
    );
    expect(
      await errorOf({
        'items': [
          {'title': 'a', 'due_date': '내일'},
        ],
      }),
      'invalid_date',
    );
    expect(
      await errorOf({
        'items': [
          for (var i = 0; i < 21; i++) {'title': 't$i'},
        ],
      }),
      'too_many',
    );
  });
}
