import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/domain/schedule/todo_ai/todo_parse_prompt.dart';

void main() {
  test('user 글에 오늘 날짜 · 요일을 싣는다', () {
    final text = TodoParsePrompt.user('  장보기  ', DateTime(2026, 12, 6, 9));
    expect(text, contains('오늘: 2026-12-06 (일)'));
    expect(text, endsWith('장보기'));
  });

  test('코드 울타리 · 앞뒤 설명을 무시하고 읽는다', () {
    const raw =
        '여기 있어요\n```json\n{"items": [{"title": "보고서 쓰기", "due": "2026-12-07", "note": null}, '
        '{"title": "우유 사기", "due": null, "note": "2개"}]}\n```\n끝';
    expect(TodoParsePrompt.parse(raw), [
      TodoDraft(title: '보고서 쓰기', due: DateTime(2026, 12, 7)),
      const TodoDraft(title: '우유 사기', note: '2개'),
    ]);
  });

  test('틀린 날짜는 마감 없음, 빈 제목 · 모양이 틀린 항목은 버린다', () {
    const raw =
        '{"items": [{"title": "a", "due": "내일"}, {"title": "b", "due": "2026-02-31"}, '
        '{"title": "  "}, {"due": "2026-12-07"}, "c", {"title": "  여러   칸  "}]}';
    expect(TodoParsePrompt.parse(raw), const [
      TodoDraft(title: 'a'),
      TodoDraft(title: 'b'),
      TodoDraft(title: '여러 칸'),
    ]);
  });

  test('20개까지, 제목은 100자로 자른다', () {
    final items = [
      for (var i = 0; i < 25; i++) '{"title": "${i == 0 ? '가' * 120 : 't$i'}"}',
    ];
    final drafts = TodoParsePrompt.parse('{"items": [${items.join(',')}]}');
    expect(drafts, hasLength(kTodoDraftMax));
    expect(drafts.first.title, '가' * kTodoTitleMax);
  });

  test('읽을 수 없으면 빈 목록', () {
    expect(TodoParsePrompt.parse('없음'), isEmpty);
    expect(TodoParsePrompt.parse('{"items": '), isEmpty);
    expect(TodoParsePrompt.parse('{"items": 3}'), isEmpty);
    expect(TodoParsePrompt.parse('[1]'), isEmpty);
  });
}
