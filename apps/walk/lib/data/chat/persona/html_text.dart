import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

/// HTML 에서 본문 글을 뽑는 순수 함수들(설계 2026-12-19 import §4).

/// 어디서든 빼는 요소.
const _dropAlways =
    'script, style, noscript, template, iframe, svg, canvas, object, embed, '
    'button, select, input, textarea';

/// 본문을 찾을 때(일반 페이지) 더 빼는 요소.
const _dropChrome = 'nav, header, footer, aside, form, [role=navigation]';

const _blockTags = {
  'address',
  'article',
  'blockquote',
  'dd',
  'div',
  'dl',
  'dt',
  'figcaption',
  'figure',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'li',
  'main',
  'ol',
  'p',
  'pre',
  'section',
  'table',
  'tbody',
  'td',
  'th',
  'thead',
  'tr',
  'ul',
};

/// 문서를 읽는다.
Document parseHtml(String source) => html_parser.parse(source);

/// `<title>` 글(없으면 빈 글).
String htmlTitle(Document doc) =>
    cleanText(doc.querySelector('title')?.text ?? '');

/// 일반 페이지의 본문 — 둘레 요소를 빼고 `article` → `main` → `body` 순으로 고른다.
String pageText(Document doc) {
  for (final e in doc.querySelectorAll('$_dropAlways, $_dropChrome')) {
    e.remove();
  }
  final root =
      doc.querySelector('article') ??
      doc.querySelector('main') ??
      doc.querySelector('[role=main]') ??
      doc.body;
  return root == null ? '' : elementText(root);
}

/// [selectors] 중 처음 맞는 요소의 글에서 [drop] 요소를 뺀 것. 맞는 게 없으면 null.
String? selectedText(Document doc, List<String> selectors, {String drop = ''}) {
  for (final selector in selectors) {
    final root = doc.querySelector(selector);
    if (root == null) continue;
    final dropping = drop.isEmpty ? _dropAlways : '$_dropAlways, $drop';
    for (final e in root.querySelectorAll(dropping)) {
      e.remove();
    }
    return elementText(root);
  }
  return null;
}

/// HTML 조각(RSS 요약 등)의 글.
String fragmentText(String html) {
  final fragment = html_parser.parseFragment(html);
  for (final e in fragment.querySelectorAll(_dropAlways)) {
    e.remove();
  }
  final b = StringBuffer();
  for (final node in fragment.nodes) {
    _write(node, b);
  }
  return cleanText(b.toString());
}

/// 요소의 글 — 블록 사이는 줄바꿈.
String elementText(Element root) {
  final b = StringBuffer();
  _write(root, b);
  return cleanText(b.toString());
}

void _write(Node node, StringBuffer b) {
  if (node is Text) {
    b.write(node.data);
    return;
  }
  if (node is! Element) {
    for (final child in node.nodes) {
      _write(child, b);
    }
    return;
  }
  final tag = node.localName ?? '';
  if (tag == 'br' || tag == 'hr') {
    b.write('\n');
    return;
  }
  final block = _blockTags.contains(tag);
  if (block) b.write('\n');
  for (final child in node.nodes) {
    _write(child, b);
  }
  if (tag == 'td' || tag == 'th') b.write(' ');
  if (block) b.write('\n');
}

/// 제로폭 문자를 지우고, 줄 안 공백을 접고, 빈 줄은 하나까지.
String cleanText(String text) {
  final lines = text
      .replaceAll(RegExp('[\u200B-\u200D\u2060\uFEFF]'), '')
      .replaceAll('\r', '')
      .split('\n')
      .map((l) => l.replaceAll(RegExp(r'[ \t\u00A0\u3000]+'), ' ').trim());
  final out = <String>[];
  for (final line in lines) {
    if (line.isEmpty && (out.isEmpty || out.last.isEmpty)) continue;
    out.add(line);
  }
  while (out.isNotEmpty && out.last.isEmpty) {
    out.removeLast();
  }
  return out.join('\n');
}
