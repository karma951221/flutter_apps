import 'package:core/core.dart';

import '../../common/calendar_date.dart';
import '../../person/policy/phone_number.dart';
import '../entity/direction.dart';
import '../entity/event_type.dart';
import '../entity/gift_event.dart';
import '../entity/ledger.dart';

/// 파일에 적는 말. 도메인은 화면 언어를 모르므로 밖에서 받는다.
typedef CsvLabels = ({
  List<String> headers,
  String given,
  String received,
  String Function(GiftEvent) eventTitle,
  String Function(EventType) typeName,
});

/// 만든 CSV 를 파일로 내보낸다.
abstract interface class LedgerExporter {
  Future<Result<void>> share(String csv, String fileName);
}

/// 한 줄에 기록 하나. 행사 날짜가 이른 순, 같은 날은 적은 순이다.
///
/// 엑셀이 한글을 깨뜨리지 않게 BOM 을 붙이고 줄은 CRLF 로 끝낸다.
String buildLedgerCsv(Ledger ledger, CsvLabels labels) {
  final rows = [
    for (final (index, entry) in ledger.entries.indexed)
      (index: index, entry: entry, event: ledger.eventOf(entry)),
  ];
  // `sort` 는 순서를 지켜 주지 않아, 끝까지 같으면 읽은 순서로 가른다.
  rows.sort((a, b) {
    var order = a.event.occurredOn.compareTo(b.event.occurredOn);
    if (order == 0) order = a.entry.createdAt.compareTo(b.entry.createdAt);
    return order != 0 ? order : a.index.compareTo(b.index);
  });
  final lines = [
    _line([for (final header in labels.headers) _text(header)]),
    for (final (index: _, :entry, :event) in rows)
      _line([
        event.occurredOn.toIso(),
        _text(labels.eventTitle(event)),
        _text(labels.typeName(ledger.typeOf(event))),
        _text(ledger.personOf(entry).name),
        _phone(ledger.personOf(entry).phone),
        _text(switch (entry.direction) {
          Direction.given => labels.given,
          Direction.received => labels.received,
        }),
        '${entry.amount ?? ''}',
        _text(entry.item ?? ''),
        _text(entry.memo ?? ''),
      ]),
  ];
  return '\uFEFF${lines.join()}';
}

/// "주고받기_20261225.csv". 기능 이름에 파일 이름으로 못 쓰는 글자가 있으면 바꾼다.
String ledgerCsvFileName(String featureName, CalendarDate on) {
  final name = featureName
      .replaceAll('&', 'and')
      .replaceAll(RegExp(r'[\s\\/:*?"<>|]+'), '-');
  return '${name}_${on.toIso().replaceAll('-', '')}.csv';
}

/// 표 계산 프로그램이 수식으로 읽지 않게 앞에 `'` 를 붙인다. 글자 칸에만 쓴다.
String _text(String value) =>
    value.startsWith(RegExp('[=+\\-@\t\r]')) ? "'$value" : value;

/// 하이픈이 있어야 엑셀이 맨 앞 0 을 지우지 않는다. 하이픈 자리를 모르는 번호는 `'` 로 막는다.
String _phone(String? phone) {
  if (phone == null) return '';
  final text = formatPhone(phone);
  return text.startsWith('0') && !text.contains('-') ? "'$text" : _text(text);
}

String _line(List<String> cells) => '${cells.map(_quote).join(',')}\r\n';

String _quote(String cell) => cell.contains(RegExp('[,"\r\n]'))
    ? '"${cell.replaceAll('"', '""')}"'
    : cell;
