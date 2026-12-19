import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_parser.dart';

const _meta =
    '{"t":"meta","src":"zh-Hant","kind":"menu","title":"","cur":"TWD"}';
const _item =
    '{"t":"item","orig":"牛肉麵","read":"뉴러우몐","tr":"우육면","desc":"","price":"180"}';
const _end = '{"t":"end","note":""}';

/// 실제 스트림처럼 줄 경계와 어긋난 [chunk] 글자 조각으로 넣는다.
TranslationStreamParser _feed(List<String> lines, {int chunk = 7}) {
  final p = TranslationStreamParser();
  final text = lines.join('\n');
  for (var i = 0; i < text.length; i += chunk) {
    p.add(text.substring(i, i + chunk > text.length ? text.length : i + chunk));
  }
  p.close();
  return p;
}

void main() {
  // 설계 §5 끝 판정 표 · 스파이크 test_parser.py 와 같은 경우들.
  final cases = <(String, List<String>, StopKind, TranslationStatus, int)>[
    ('정상', [_meta, _item, _end], StopKind.endTurn, TranslationStatus.done, 1),
    (
      '코드펜스 · 머리말',
      ['Here is the translation:', '```jsonl', _meta, _item, _end, '```'],
      StopKind.endTurn,
      TranslationStatus.done,
      1,
    ),
    (
      'end 없이 끊김',
      [_meta, _item, '{"t":"item","orig":"滷'],
      StopKind.endTurn,
      TranslationStatus.partial,
      1,
    ),
    ('출력 상한', [_meta, _item], StopKind.maxTokens, TranslationStatus.partial, 1),
    (
      '상한인데 end 까지 옴',
      [_meta, _item, _end],
      StopKind.maxTokens,
      TranslationStatus.partial,
      1,
    ),
    ('거절', [_meta, _item], StopKind.refusal, TranslationStatus.partial, 1),
    (
      '같은 언어',
      [_meta, '{"t":"same"}'],
      StopKind.endTurn,
      TranslationStatus.same,
      0,
    ),
    (
      '글자 없음',
      [_meta, '{"t":"none","reason":"글자가 없어요"}'],
      StopKind.endTurn,
      TranslationStatus.none,
      0,
    ),
    ('아무것도 없음', [], StopKind.endTurn, TranslationStatus.failed, 0),
    ('meta 만', [_meta, _end], StopKind.endTurn, TranslationStatus.failed, 0),
    (
      '모르는 t · 깨진 줄',
      [_meta, '{"t":"zzz"}', 'not json', '[1,2]', _item, _end],
      StopKind.endTurn,
      TranslationStatus.done,
      1,
    ),
    (
      'tr 빠진 항목은 버림',
      [_meta, '{"t":"item","orig":"牛肉麵"}', _end],
      StopKind.endTurn,
      TranslationStatus.failed,
      0,
    ),
    (
      '한 줄에 두 객체도 읽음',
      [_meta, '$_item$_item', _end],
      StopKind.endTurn,
      TranslationStatus.done,
      2,
    ),
    (
      '객체 뒤 깨진 꼬리',
      [_meta, '$_item trailing', _end],
      StopKind.endTurn,
      TranslationStatus.done,
      1,
    ),
    (
      'CRLF',
      ['$_meta\r', '$_item\r', '$_end\r'],
      StopKind.endTurn,
      TranslationStatus.done,
      1,
    ),
    (
      '섹션만 있으면 실패',
      [_meta, '{"t":"section","orig":"麵食類","tr":"면 요리"}', _end],
      StopKind.endTurn,
      TranslationStatus.failed,
      0,
    ),
  ];

  for (final (name, lines, stop, want, items) in cases) {
    test(name, () {
      final p = _feed(lines);
      expect(p.outcome(stop), want);
      expect(p.lines.whereType<TranslationItem>(), hasLength(items));
    });
  }

  test('조각 크기와 상관없이 같은 결과', () {
    for (final chunk in [1, 3, 17, 1000]) {
      final p = _feed([_meta, _item, _item, _end], chunk: chunk);
      expect(p.lines, hasLength(2), reason: 'chunk $chunk');
      expect(p.ended, isTrue);
    }
  });

  test('meta · 항목 필드를 읽는다', () {
    final p = _feed([
      _meta,
      '{"t":"section","orig":"麵食類","tr":"면 요리"}',
      _item,
      '{"t":"text","orig":"「本日」","tr":"\\"오늘\\" 한정"}',
      '{"t":"end","note":"일부 흐림"}',
    ]);
    expect(p.meta?.srcLang, 'zh-Hant');
    expect(p.meta?.kind, TranslationKind.menu);
    expect(p.meta?.currency, 'TWD');
    expect(p.lines[0], const TranslationLine.section(orig: '麵食類', tr: '면 요리'));
    expect(
      p.lines[1],
      const TranslationLine.item(
        orig: '牛肉麵',
        tr: '우육면',
        reading: '뉴러우몐',
        price: '180',
      ),
    );
    expect(p.lines[2], const TranslationLine.text(orig: '「本日」', tr: '"오늘" 한정'));
    expect(p.note, '일부 흐림');
  });

  test('긴 글은 자른다', () {
    final long = 'a' * 900;
    final p = _feed([
      '{"t":"item","orig":"$long","tr":"$long","desc":"$long"}',
    ]);
    final item = p.lines.single as TranslationItem;
    expect(item.orig.length, TranslationStreamParser.maxOrig);
    expect(item.tr.length, TranslationStreamParser.maxTr);
    expect(item.desc.length, TranslationStreamParser.maxDesc);
  });

  test('add 는 끝난 줄의 이벤트만 돌려준다', () {
    final p = TranslationStreamParser();
    expect(p.add(_meta), isEmpty);
    final events = p.add('\n$_item\n');
    expect(events.map((e) => e.runtimeType), [ParsedMeta, ParsedLine]);
  });
}
