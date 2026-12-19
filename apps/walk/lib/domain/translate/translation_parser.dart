import 'dart:convert';

import '../chat/chat_model.dart';
import 'translation.dart';

/// 모델이 첫 줄에 준 정보.
class TranslationMeta {
  const TranslationMeta({
    this.srcLang,
    this.kind,
    this.title = '',
    this.currency = '',
  });

  final String? srcLang;
  final TranslationKind? kind;
  final String title;
  final String currency;
}

/// 파서가 한 줄에서 꺼낸 것.
sealed class TranslationParseEvent {
  const TranslationParseEvent();
}

final class ParsedMeta extends TranslationParseEvent {
  const ParsedMeta(this.meta);
  final TranslationMeta meta;
}

final class ParsedLine extends TranslationParseEvent {
  const ParsedLine(this.line);
  final TranslationLine line;
}

/// `same` · `none` — 결과가 없다는 답.
final class ParsedSpecial extends TranslationParseEvent {
  const ParsedSpecial(this.status, this.reason);
  final TranslationStatus status;
  final String reason;
}

final class ParsedEnd extends TranslationParseEvent {
  const ParsedEnd(this.note);
  final String note;
}

/// 번역 응답(JSON Lines)을 조각 단위로 받아 줄마다 읽는다 — 설계 §5.
///
/// 지시문 원본: `tool/translate_spike/system_prompt.md`. 규칙(스파이크 `spike.py` 와 같다):
/// - 코드펜스 · 머리말 · 깨진 줄 · 모르는 `t` 는 건너뛴다([skipped]).
/// - 한 줄에 객체를 붙여 써도(`{…}{…}`) 차례로 읽는다.
/// - `orig` · `tr` 가 빈 항목 · 글은 버린다. 긴 글은 자른다.
/// - 끝 판정은 [outcome].
class TranslationStreamParser {
  final _buffer = StringBuffer();

  TranslationMeta? meta;
  final lines = <TranslationLine>[];
  TranslationStatus? special;
  String note = '';
  bool ended = false;
  int skipped = 0;

  static const maxOrig = 200;
  static const maxTr = 300;
  static const maxDesc = 500;
  static const maxReading = 200;
  static const maxPrice = 40;
  static const maxNote = 300;

  /// 조각 하나를 넣고, 그 사이 끝난 줄에서 꺼낸 것을 돌려준다.
  List<TranslationParseEvent> add(String chunk) {
    _buffer.write(chunk);
    final text = _buffer.toString();
    final cut = text.lastIndexOf('\n');
    if (cut < 0) return const [];
    _buffer
      ..clear()
      ..write(text.substring(cut + 1));
    return [
      for (final line in text.substring(0, cut).split('\n')) ..._line(line),
    ];
  }

  /// 스트림이 끝났다 — 남은 조각을 마지막 줄로 읽는다.
  List<TranslationParseEvent> close() {
    final rest = _buffer.toString();
    _buffer.clear();
    return _line(rest);
  }

  /// 끝 판정(설계 §5 표).
  TranslationStatus outcome(StopKind stop) {
    final hasContent = lines.any((l) => l is! TranslationSection);
    if (hasContent) {
      final cut = stop == StopKind.maxTokens || stop == StopKind.refusal;
      return ended && !cut ? TranslationStatus.done : TranslationStatus.partial;
    }
    return special ?? TranslationStatus.failed;
  }

  List<TranslationParseEvent> _line(String raw) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('```')) return const [];
    final out = <TranslationParseEvent>[];
    for (final piece in _objects(line)) {
      final Object? obj;
      try {
        obj = jsonDecode(piece);
      } on FormatException {
        skipped++;
        continue;
      }
      final event = obj is Map<String, Object?> ? _accept(obj) : null;
      if (event == null) {
        skipped++;
      } else {
        out.add(event);
      }
    }
    return out;
  }

  TranslationParseEvent? _accept(Map<String, Object?> o) {
    String s(String key, int max) {
      final v = o[key];
      if (v is! String) return '';
      final t = v.trim();
      return t.length > max ? t.substring(0, max) : t;
    }

    switch (o['t']) {
      case 'meta':
        final m = TranslationMeta(
          srcLang: s('src', 20).isEmpty ? null : s('src', 20),
          kind: TranslationKind.values.asNameMap()[o['kind']],
          title: s('title', maxOrig),
          currency: s('cur', 3).toUpperCase(),
        );
        meta = m;
        return ParsedMeta(m);
      case 'item':
        final orig = s('orig', maxOrig);
        final tr = s('tr', maxTr);
        if (orig.isEmpty || tr.isEmpty) return null;
        return _add(
          TranslationLine.item(
            orig: orig,
            tr: tr,
            reading: s('read', maxReading),
            desc: s('desc', maxDesc),
            price: s('price', maxPrice),
          ),
        );
      case 'text':
        final orig = s('orig', maxOrig);
        final tr = s('tr', maxTr);
        if (orig.isEmpty || tr.isEmpty) return null;
        return _add(TranslationLine.text(orig: orig, tr: tr));
      case 'section':
        final orig = s('orig', maxOrig);
        if (orig.isEmpty) return null;
        return _add(TranslationLine.section(orig: orig, tr: s('tr', maxTr)));
      case 'same':
        special = TranslationStatus.same;
        return const ParsedSpecial(TranslationStatus.same, '');
      case 'none':
        special = TranslationStatus.none;
        note = s('reason', maxNote);
        return ParsedSpecial(TranslationStatus.none, note);
      case 'end':
        ended = true;
        final n = s('note', maxNote);
        if (n.isNotEmpty) note = n;
        return ParsedEnd(n);
    }
    return null;
  }

  ParsedLine _add(TranslationLine line) {
    lines.add(line);
    return ParsedLine(line);
  }

  /// 한 줄을 맨 바깥 `{…}` 덩어리로 나눈다(문자열 안 괄호 · 이스케이프는 건너뜀).
  /// 덩어리 밖에 글이 남으면(머리말 · 깨진 꼬리) 그 조각도 돌려줘 [skipped] 로 센다.
  static List<String> _objects(String line) {
    final out = <String>[];
    var depth = 0;
    var start = -1;
    var inString = false;
    var escaped = false;
    var strayStart = -1;
    for (var i = 0; i < line.length; i++) {
      final c = line[i];
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (c == r'\') {
          escaped = true;
        } else if (c == '"') {
          inString = false;
        }
        continue;
      }
      if (c == '"' && depth > 0) {
        inString = true;
      } else if (c == '{') {
        if (depth == 0) {
          if (strayStart >= 0) {
            out.add(line.substring(strayStart, i));
            strayStart = -1;
          }
          start = i;
        }
        depth++;
      } else if (c == '}' && depth > 0) {
        depth--;
        if (depth == 0) out.add(line.substring(start, i + 1));
      } else if (depth == 0 && strayStart < 0 && !' ,\t'.contains(c)) {
        strayStart = i;
      }
    }
    if (depth > 0) out.add(line.substring(start));
    if (strayStart >= 0) out.add(line.substring(strayStart));
    return out;
  }
}
