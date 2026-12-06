import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_fill/ai_fill_forms.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';

import '../../support/ai_fill_fakes.dart';

void main() {
  const form = NoteForm();

  test('채우면 status · echo · hint 를 모델에, 초안은 fill 로', () async {
    final r = await form.run({'text': ' 우유 '});
    expect(r.isError, isFalse);
    expect(r.fill, const NoteDraft('우유'));
    expect(r.summary, const ToolSummary(kind: ChatToolKind.fillForm, count: 1));
    final json = jsonDecode(r.json) as Map<String, Object?>;
    expect(json['status'], 'form_ready');
    expect(json['text'], '우유');
    expect(json['hint'], form.hint);
    expect(r.toString(), isNot(contains('우유')));
  });

  test('거절이면 {"error": code} · fill 없음', () async {
    final r = await form.run({'text': ''});
    expect(r.isError, isTrue);
    expect(r.fill, isNull);
    expect(jsonDecode(r.json), {'error': 'invalid_text'});
    expect(r.summary?.kind, ChatToolKind.fillForm);
  });

  test('던지면 tool_failed', () async {
    final r = await form.run({'text': 'boom'});
    expect(jsonDecode(r.json), {'error': 'tool_failed'});
  });

  test('도구 이름 꼴 fill_<기능>_form 이면 fillForm, 할 일은 아직 todoForm', () {
    expect(chatToolKindOf('fill_note_form'), ChatToolKind.fillForm);
    expect(chatToolKindOf('fill_event_form'), ChatToolKind.fillForm);
    expect(chatToolKindOf('fill_todo_form'), ChatToolKind.todoForm);
    expect(chatToolKindOf('fill__form'), ChatToolKind.other);
    expect(chatToolKindOf('fill_note'), ChatToolKind.other);
  });

  test('등록 목록은 이름으로 찾는다', () {
    const forms = AiFillForms.of([form]);
    expect(forms.byName(NoteForm.toolName), same(form));
    expect(forms.byName('fill_x_form'), isNull);
  });
}
