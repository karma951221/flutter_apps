import 'dart:convert';

import 'package:characters/characters.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

import '../chat_model.dart';
import '../memory/chat_memory_store.dart';
import 'tool_result.dart';
import 'tool_summary.dart';

/// 모델이 저장된 지난 대화(질문 · 답 글)를 찾는 도구 `search_chats`. 임시 대화 · 자동 기억을
/// 끈 질문에는 싣지 않는다(ChatSession). 결과는 인용 칩을 만들지 않는다.
@lazySingleton
class ChatSearchTools {
  ChatSearchTools(this._store);

  final ChatMemoryStore _store;

  static const searchChatsName = 'search_chats';

  /// 결과 턴 수 · 낱말 수 · 발췌 글자 · 결과 전체 글자 한도.
  static const maxHits = 8;
  static const maxTerms = 5;
  static const questionChars = 150;
  static const answerChars = 300;
  static const maxTotalChars = 4000;

  static const ToolSpec spec = ToolSpec(
    name: searchChatsName,
    description:
        '사용자와 예전에 나눈 대화(저장된 질문 · 답)에서 낱말을 찾는다. 위키에 없는 지난 이야기를 '
        '찾을 때 쓴다. 공백으로 나눈 낱말 중 하나라도 든 턴을 최근 순으로 최대 8개, '
        '대화 제목 · 날짜 · 질문 · 답 발췌로 돌려준다.',
    parameters: {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description': '찾을 낱말(공백으로 여러 개, 최대 5개). 문장보다 핵심 낱말이 잘 찾힌다',
        },
        'from': {'type': 'string', 'description': '시작 날짜 yyyy-MM-dd(포함), 선택'},
        'to': {'type': 'string', 'description': '끝 날짜 yyyy-MM-dd(포함), 선택'},
      },
      'required': ['query'],
    },
  );

  static final _day = DateFormat('yyyy-MM-dd');
  static final _spaces = RegExp(r'\s+');

  Future<ToolResult> run(Map<String, Object?> input) async {
    try {
      final query = input['query'];
      if (query is! String || query.trim().isEmpty) {
        return _error('invalid_query');
      }
      final terms = query.trim().split(_spaces).take(maxTerms).toList();
      final from = _date(input['from']);
      final toDay = _date(input['to']);
      if (input['from'] != null && from == null ||
          input['to'] != null && toDay == null) {
        return _error('invalid_range');
      }
      final to = toDay == null
          ? null
          : DateTime(toDay.year, toDay.month, toDay.day + 1);
      final hits = await _store.searchTurns(
        terms: terms,
        from: from,
        to: to,
        limit: maxHits,
      );
      final out = <Map<String, Object?>>[];
      var total = 0;
      for (final h in hits) {
        final item = {
          'conversation': h.title,
          'date': _day.format(h.askedAt),
          'question': excerpt(h.question, terms, questionChars),
          'answer': excerpt(h.answer, terms, answerChars),
        };
        final size = jsonEncode(item).length;
        if (out.isNotEmpty && total + size > maxTotalChars) break;
        total += size;
        out.add(item);
      }
      return ToolResult(
        json: jsonEncode({
          'results': out,
          if (out.isEmpty) 'hint': '지난 대화에서 찾지 못했다',
        }),
        summary: ToolSummary(kind: ChatToolKind.searchChats, count: out.length),
      );
    } catch (_) {
      return _error('tool_failed');
    }
  }

  /// [text] 에서 처음 나온 낱말 둘레 [max] 글자(grapheme). 앞뒤를 자르면 '…'.
  static String excerpt(String text, List<String> terms, int max) {
    final flat = text.replaceAll(_spaces, ' ').trim();
    final chars = flat.characters;
    if (chars.length <= max) return flat;
    final lower = flat.toLowerCase();
    var at = -1;
    for (final t in terms) {
      final i = lower.indexOf(t.toLowerCase());
      if (i >= 0 && (at < 0 || i < at)) at = i;
    }
    // 코드 유닛 위치 → grapheme 위치.
    final startChar = at < 0
        ? 0
        : flat.substring(0, at).characters.length - max ~/ 3;
    final start = startChar < 0 ? 0 : startChar;
    final end = start + max > chars.length ? chars.length : start + max;
    final body = chars.getRange(start, end).string;
    return '${start > 0 ? '…' : ''}$body${end < chars.length ? '…' : ''}';
  }

  static DateTime? _date(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return null;
    try {
      final d = _day.parseStrict(raw.trim());
      return DateTime(d.year, d.month, d.day);
    } on FormatException {
      return null;
    }
  }

  static ToolResult _error(String code) => ToolResult(
    json: '{"error":"$code"}',
    isError: true,
    summary: const ToolSummary(
      kind: ChatToolKind.searchChats,
      count: 0,
      isError: true,
    ),
  );
}
