import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/chat/persona/html_text.dart';

void main() {
  test('일반 페이지: 둘레를 빼고 article 을 고르며 블록 사이는 줄바꿈', () {
    final doc = parseHtml('''
<html><head><title> 내 글 &amp; 생각 </title><style>p{}</style></head>
<body>
  <header>사이트 머리</header><nav>메뉴</nav>
  <article><h1>제목</h1><p>첫&nbsp;&nbsp;문단&lt;입니다&gt;</p>
  <p>둘째<br>줄</p><script>alert(1)</script><ul><li>하나</li><li>둘</li></ul></article>
  <footer>저작권</footer>
</body></html>''');
    expect(htmlTitle(doc), '내 글 & 생각');
    expect(pageText(doc), '제목\n\n첫 문단<입니다>\n\n둘째\n줄\n\n하나\n\n둘');
  });

  test('article 이 없으면 main, 그것도 없으면 body', () {
    expect(
      pageText(parseHtml('<body><main><p>본문</p></main><p>밖</p></body>')),
      '본문',
    );
    expect(pageText(parseHtml('<body><div>그냥 글</div></body>')), '그냥 글');
  });

  test('선택자 본문에서 지정한 요소를 뺀다 · 없으면 null', () {
    final doc = parseHtml(
      '<div class="se-main-container"><p>글</p>'
      '<div class="se-oglink">링크 카드</div><p>끝\u200B</p></div>',
    );
    expect(
      selectedText(doc, const [
        '.none',
        '.se-main-container',
      ], drop: '.se-oglink'),
      '글\n\n끝',
    );
    expect(selectedText(parseHtml('<p>x</p>'), const ['.none']), isNull);
  });

  test('조각 글 · 공백 정리', () {
    expect(fragmentText('<p>요약</p><img src=x>  이어서'), '요약\n이어서');
    expect(cleanText('  a \t b \n\n\n\n c  \n'), 'a b\n\nc');
  });
}
