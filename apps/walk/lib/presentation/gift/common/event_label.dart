import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/gift/common/text.dart';
import '../../../domain/gift/ledger/entity/event_type.dart';
import '../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../domain/gift/ledger/entity/ledger.dart';
import '../../../domain/gift/ledger/policy/comparison.dart';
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
    EventOwner.me => l10n.walkGiveEventMine(typeName),
    EventOwner.person =>
      ownerName == null ? typeName : l10n.walkGiveEventOf(ownerName, typeName),
    EventOwner.none => l10n.walkGiveEventInMonth(
      DateFormat.yMMMM(
        l10n.localeName,
      ).format(event.occurredOn.toLocalDateTime()),
      typeName,
    ),
  };
}

/// "100,000원 · 물건 1개". 한 건뿐인 물건은 이름을, 비었으면 "–" 를 보인다.
String sideLabel(AppLocalizations l10n, Side side) {
  if (side.isEmpty) return '–';
  if (side.singleItem case final item?) return item;
  return [
    if (side.amount > 0) formatWon(l10n, side.amount),
    if (side.items > 0) l10n.walkGiveItemCount(side.items),
  ].join(' · ');
}

/// 한 줄에 여러 건을 적을 때 물건 이름을 줄이는 길이. 뒤의 금액과 "외 1건"이 밀려나지 않게 한다.
const _itemMaxLength = 20;

/// 한 건에 주고받은 것. "80,000원" · "핸드크림" · "핸드크림 · 50,000원".
String entryLabel(AppLocalizations l10n, GiftEntry entry) => [
  if (entry.item case final item?)
    textLength(item) > _itemMaxLength
        ? '${truncateText(item, _itemMaxLength)}…'
        : item,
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
