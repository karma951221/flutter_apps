import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/ledger/entity/entry_draft.dart';
import 'package:walk/domain/gift/ledger/entity/event_choice.dart';
import 'package:walk/domain/gift/ledger/entity/event_type.dart';
import 'package:walk/domain/gift/ledger/entity/gift_entry.dart';
import 'package:walk/domain/gift/ledger/entity/ledger.dart';
import 'package:walk/domain/gift/ledger/entity/person_ref.dart';
import 'package:walk/domain/gift/person/entity/person.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/ledger/entity/direction.dart';

import 'gift_fakes.dart';

/// 화면 테스트가 장부를 채우고 읽는 지름길.
extension LedgerSeed on TestApp {
  Future<Ledger> readLedger() async => okOf(await ledger.get());

  /// 이름이 같은 사람이 없으면 만든다.
  Future<Person> personNamed(String name) async =>
      (await readLedger()).people.where((p) => p.name == name).firstOrNull ??
      okOf(await people.save(PersonDraft(name: name)));

  /// [event] 가 없으면 [on] 의 행사를 찾거나 만든다.
  Future<GiftEntry> addEntry(
    String name, {
    Direction direction = Direction.given,
    String type = BuiltinEventTypes.wedding,
    int? amount,
    String item = '',
    CalendarDate? on,
    EventChoice? event,
  }) async => okOf(
    await ledger.saveEntry(
      EntryDraft(
        person: PersonRef.existing(await personNamed(name)),
        direction: direction,
        typeId: type,
        amount: amount,
        item: item,
        event:
            event ??
            EventChoice.auto(on ?? CalendarDate.fromDateTime(clock.now())),
      ),
    ),
  );
}
