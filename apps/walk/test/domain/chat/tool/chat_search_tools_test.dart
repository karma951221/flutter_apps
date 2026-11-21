import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/memory/chat_memory_store.dart';
import 'package:walk/domain/chat/tool/chat_search_tools.dart';
import 'package:walk/domain/chat/tool/tool_summary.dart';

import '../../../support/fake_chat_memory.dart';

ChatSearchHit _hit(int seq, {String q = '질문', String a = '답'}) => (
  conversationId: 'c1',
  title: '제목$seq',
  seq: seq,
  question: q,
  answer: a,
  askedAt: DateTime(2026, 11, seq, 9),
);

void main() {
  late FakeChatMemoryStore store;
  late ChatSearchTools tools;

  setUp(() {
    store = FakeChatMemoryStore();
    tools = ChatSearchTools(store);
  });

  Map<String, Object?> decode(String json) =>
      jsonDecode(json) as Map<String, Object?>;

  test('낱말을 공백으로 나눠 최대 5개, 날짜는 로컬 하루 경계로', () async {
    await tools.run({
      'query': ' 이사  계획 a b c d e ',
      'from': '2026-11-01',
      'to': '2026-11-03',
    });

    final search = store.searches.single;
    expect(search.terms, ['이사', '계획', 'a', 'b', 'c']);
    expect(search.from, DateTime(2026, 11, 1));
    expect(search.to, DateTime(2026, 11, 4));
  });

  test('결과는 대화 제목 · 날짜 · 발췌, 요약은 개수', () async {
    store.hits = [_hit(2, q: '이사 언제?', a: '다음 달')];

    final result = await tools.run({'query': '이사'});

    expect(result.isError, isFalse);
    expect(decode(result.json), {
      'results': [
        {
          'conversation': '제목2',
          'date': '2026-11-02',
          'question': '이사 언제?',
          'answer': '다음 달',
        },
      ],
    });
    expect(
      result.summary,
      const ToolSummary(kind: ChatToolKind.searchChats, count: 1),
    );
    expect(result.entryIds, isEmpty);
  });

  test('없으면 빈 목록과 안내', () async {
    final result = await tools.run({'query': '없음'});

    expect(decode(result.json)['results'], isEmpty);
    expect(decode(result.json)['hint'], isNotNull);
  });

  test('전체 글자 한도를 넘기면 거기서 자른다', () async {
    final long = '가' * 1000;
    store.hits = [for (var i = 1; i <= 8; i++) _hit(i, q: long, a: long)];

    final result = await tools.run({'query': '가'});

    final results = decode(result.json)['results']! as List;
    expect(results.length, lessThan(8));
    expect(result.json.length, lessThan(ChatSearchTools.maxTotalChars + 200));
  });

  test('빈 검색어 · 잘못된 날짜는 오류', () async {
    expect((await tools.run({'query': ' '})).isError, isTrue);
    expect(
      (await tools.run({'query': 'x', 'from': '11월'})).json,
      contains('invalid_range'),
    );
    expect(store.searches, isEmpty);
  });

  group('excerpt', () {
    test('짧으면 그대로(공백 묶음은 하나로)', () {
      expect(ChatSearchTools.excerpt('a\n\nb', ['a'], 10), 'a b');
    });

    test('길면 처음 나온 낱말 둘레를 잘라 … 을 붙인다', () {
      final text = '${'앞' * 50}이사${'뒤' * 50}';

      final out = ChatSearchTools.excerpt(text, ['이사'], 30);

      expect(out, startsWith('…'));
      expect(out, endsWith('…'));
      expect(out, contains('이사'));
      expect(out.length, 32);
    });

    test('낱말이 없으면 앞에서부터', () {
      final out = ChatSearchTools.excerpt('가' * 40, ['x'], 10);

      expect(out, '${'가' * 10}…');
    });
  });
}
