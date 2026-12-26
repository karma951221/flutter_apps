import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/gift/common/text.dart';
import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../domain/gift/ledger/entity/ledger.dart';
import '../../../domain/gift/ledger/policy/comparison.dart';
import '../../../domain/gift/ledger/policy/ledger_validator.dart';
import '../../../domain/gift/ledger/policy/tally.dart';
import 'format.dart';

extension EventTypeLabel on EventType {
  /// 기본 유형은 DB 에 한국어 이름으로 들어 있고 바꿀 수 없으므로 화면 언어로 보인다.
  String label(AppLocalizations l10n) => _builtinName(l10n, id) ?? name;
}

/// 새 유형 이름이 겹치는지 볼 때 쓰는, 기본 유형의 지금 언어 이름.
List<String> shownBuiltinTypeNames(AppLocalizations l10n) => [
  for (final seed in BuiltinEventTypes.seeds) ?_builtinName(l10n, seed.id),
];

String? _builtinName(AppLocalizations l10n, String typeId) => switch (typeId) {
  BuiltinEventTypes.wedding => l10n.walkGiveTypeWedding,
  BuiltinEventTypes.funeral => l10n.walkGiveTypeFuneral,
  BuiltinEventTypes.birthday => l10n.walkGiveTypeBirthday,
  BuiltinEventTypes.firstBirthday => l10n.walkGiveTypeFirstBirthday,
  BuiltinEventTypes.holiday => l10n.walkGiveTypeHoliday,
  BuiltinEventTypes.other => l10n.walkGiveTypeOther,
  _ => null,
};

/// 이름이 있으면 그대로, 없으면 "민수 결혼" · "내 결혼" · "2026년 2월 명절".
///
/// 주인은 주고받은 사람이다. 장례 · 돌잔치에서는 고인도 아이도 아니므로
/// "민수 장례" 대신 "민수네 장례"처럼 그 집의 행사로 부른다.
/// [ownerName] 은 남의 행사일 때만 쓴다. 아직 모르면 유형만 보인다.
String eventLabel(
  AppLocalizations l10n,
  GiftEvent event,
  EventType type,
  String? ownerName,
) {
  if (event.title case final title?) return title;
  final typeName = type.label(l10n);
  return switch (event.owner) {
    EventOwner.me => _myEvent(l10n, type),
    EventOwner.person =>
      ownerName == null ? typeName : _eventOf(l10n, type, ownerName),
    EventOwner.none => l10n.walkGiveEventInMonth(
      DateFormat.yMMMM(
        l10n.localeName,
      ).format(event.occurredOn.toLocalDateTime()),
      typeName,
    ),
  };
}

String _myEvent(AppLocalizations l10n, EventType type) => switch (type.id) {
  BuiltinEventTypes.funeral => l10n.walkGiveFuneralMine,
  BuiltinEventTypes.firstBirthday => l10n.walkGiveFirstBirthdayMine,
  _ => l10n.walkGiveEventMine(_typeInPhrase(l10n, type)),
};

/// 미리 채우거나 굳힌 이름도 저장할 수 있게, 길이를 넘으면 [ownerName] 을 줄인다.
String _eventOf(AppLocalizations l10n, EventType type, String ownerName) {
  String build(String name) => switch (type.id) {
    BuiltinEventTypes.funeral => l10n.walkGiveFuneralOf(name),
    BuiltinEventTypes.firstBirthday => l10n.walkGiveFirstBirthdayOf(name),
    _ => l10n.walkGiveEventOf(name, _typeInPhrase(l10n, type)),
  };
  final label = build(ownerName);
  final over = textLength(label) - EntryLimits.eventTitle;
  if (over <= 0) return label;
  // 줄임표 한 글자까지 더 뺀다.
  return build('${truncateText(ownerName, textLength(ownerName) - over - 1)}…');
}

/// 영어 "My wedding"처럼 사람 뒤에 오는 유형. 만든 유형은 고유 이름일 수 있어 적은 그대로 둔다.
String _typeInPhrase(AppLocalizations l10n, EventType type) =>
    _builtinName(l10n, type.id)?.toLowerCase() ?? type.name;

/// "100,000원 · 물건 1개". 한 건뿐인 물건은 이름을, 비었으면 "–" 를 보인다.
String sideLabel(AppLocalizations l10n, Side side) {
  if (side.isEmpty) return '–';
  if (side.singleItem case final item?) return _shortItem(item);
  return [
    if (side.amount > 0) formatWon(l10n, side.amount),
    if (side.items > 0) l10n.walkGiveItemCount(side.items),
  ].join(' · ');
}

/// 한 줄에 여러 건을 적을 때 물건 이름을 줄이는 길이. 뒤의 금액과 "외 1건"이 밀려나지 않게 한다.
const _itemMaxLength = 20;

String _shortItem(String item) => textLength(item) > _itemMaxLength
    ? '${truncateText(item, _itemMaxLength)}…'
    : item;

/// 한 건에 주고받은 것. "80,000원" · "핸드크림" · "핸드크림 · 50,000원".
String entryLabel(AppLocalizations l10n, GiftEntry entry) => [
  if (entry.item case final item?) _shortItem(item),
  if (entry.amount case final amount?) formatWon(l10n, amount),
].join(' · ');

/// 반대쪽 기록을 한 줄에 하나씩, 나머지는 "외 1건". 없으면 빈 글.
///
/// 해마다 오는 유형은 연도를 앞에 붙인다. [showEvent] 로 행사 이름을 함께 보일 때는
/// 이름에 이미 연도가 있으면(이름 없는 명절) 붙이지 않는다.
String counterpartLabel(
  AppLocalizations l10n,
  Ledger ledger,
  Counterpart counterpart, {
  bool showEvent = false,
}) {
  String line(GiftEntry entry) {
    final event = ledger.eventOf(entry);
    final eventHasYear =
        showEvent && event.title == null && event.owner == EventOwner.none;
    final text = [
      entryLabel(l10n, entry),
      if (showEvent)
        eventLabel(
          l10n,
          event,
          ledger.typeOf(event),
          ledger.ownerOf(event)?.name,
        ),
    ].join(' · ');
    return BuiltinEventTypes.isYearly(event.typeId) && !eventHasYear
        ? '${event.occurredOn.year} $text'
        : text;
  }

  return [
    for (final entry in counterpart.recent) line(entry),
    if (counterpart.more > 0) l10n.walkGiveMoreEntries(counterpart.more),
  ].join('\n');
}
