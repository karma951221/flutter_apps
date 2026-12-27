import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../ai_action/ai_action.dart';
import '../../chat/chat_model.dart';
import '../../chat/tool/tool_input.dart';
import '../common/calendar_date.dart';
import '../common/text.dart';
import '../ledger/entity/direction.dart';
import '../ledger/entity/entry_draft.dart';
import '../ledger/entity/event_choice.dart';
import '../ledger/entity/event_type.dart';
import '../ledger/entity/gift_entry.dart';
import '../ledger/entity/gift_event.dart';
import '../ledger/entity/ledger.dart';
import '../ledger/entity/person_ref.dart';
import '../ledger/policy/ledger_validator.dart';
import '../ledger/policy/tally.dart';
import '../ledger/usecase/ledger_use_case.dart';
import '../person/entity/person.dart';

/// 주고받기 AI 모드 도구 — 찾기 · 적기 · 고치기 · 지우기.
///
/// 사람 · 행사 찾기와 검증은 화면과 같은 [LedgerUseCase] 가 한다. 전화번호는 모델에 보내지 않는다.
/// 행사 · 사람 · 유형 자체를 고치거나 지우는 것은 도구로 열지 않고 화면으로 보낸다(함께 지워지는 것이 많다).
@lazySingleton
class GiftActions extends AiActionGroup {
  GiftActions(this._ledger, this._clock);

  final LedgerUseCase _ledger;
  final Clock _clock;

  @override
  String get rule =>
      '주고받기(경조사비 · 선물 장부): 누구에게 얼마를 주고받았는지는 gift_list 로 읽고, 합계는 결과의 totals 를 '
      '그대로 말한다(직접 더하지 않는다). 주거나 받았다고 하면 gift_create 로 한 건씩 바로 적는다. 사용자가 준 '
      '것은 given, 받은 것은 received. 누가 · 무엇을(금액이나 물건) 이 빠졌으면 묻는다. 행사를 말하지 않았으면 '
      'type 은 other(gift_list 의 types 에 없으면 묻는다). similar_person 이면 gift_list 의 person 으로 찾아 같은 사람인지 묻고, person_id 나 '
      'new_person 으로 다시 부른다. ambiguous_person 이면 어느 사람인지 묻고 person_id 를 준다. 고치기 · '
      '지우기는 gift_list 로 entry_id 를 찾아 gift_update · gift_delete(사용자가 화면에서 확인해야 지워진다). '
      '행사 날짜 · 사람 이름 · 유형을 고치는 일은 screen_open 으로 gift 를 연다.';

  @override
  late final List<AiAction> actions = [
    _GiftList(this),
    _GiftCreate(this),
    _GiftUpdate(this),
    _GiftDelete(this),
  ];

  static const listName = 'gift_list';
  static const createName = 'gift_create';
  static const updateName = 'gift_update';
  static const deleteName = 'gift_delete';

  /// 한 번에 읽는 최대 기록 · 사람 수, 확인 카드에 보이는 제목 수, 한 번에 지우는 최대 수.
  static const maxListItems = 80;
  static const maxPeople = 20;
  static const previewTitles = 5;
  static const maxDelete = 20;

  static const _typeDescription =
      '행사 유형: wedding(결혼) · funeral(장례) · birthday(생일) · first_birthday(돌잔치) · '
      'holiday(명절) · other(기타), 또는 gift_list 의 types 에 있는 이름';

  static const _builtinPrefix = 'builtin.';

  /// 기본 유형은 짧은 이름(`wedding`) · 한국어 이름, 만든 유형은 이름으로 찾는다.
  static EventType? _typeOf(Ledger ledger, Object? input) {
    if (input is! String) return null;
    final key = input.trim().toLowerCase();
    return ledger.types
        .where(
          (t) =>
              t.id == '$_builtinPrefix$key' || t.name.toLowerCase() == key,
        )
        .firstOrNull;
  }

  static String _typeKey(EventType t) =>
      t.isBuiltin && t.id.startsWith(_builtinPrefix)
      ? t.id.substring(_builtinPrefix.length)
      : t.name;

  static Direction? _directionOf(Object? input) =>
      input is String ? Direction.values.asNameMap()[input.trim()] : null;

  static Map<String, Object?> _echo(Ledger ledger, GiftEntry e) {
    final event = ledger.eventOf(e);
    return {
      'entry_id': e.id,
      'person_id': e.personId,
      'person': ledger.personOf(e).name,
      'direction': e.direction.name,
      'type': _typeKey(ledger.typeOf(event)),
      'event_title': ?event.title,
      'date': event.occurredOn.toIso(),
      'amount': ?e.amount,
      'item': ?e.item,
      'memo': ?e.memo,
    };
  }

  /// 카드 제목 — "김민수 · 핸드크림 · ₩50,000". 준 것인지 받은 것인지는 카드 라벨이 말한다.
  static String _title(Ledger ledger, GiftEntry e) => [
    ledger.personOf(e).name,
    ?e.item,
    if (e.amount case final amount?) _won(amount),
  ].join(' · ');

  static String _won(int amount) =>
      '₩${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',')}';

  static DateTime _day(Ledger ledger, GiftEntry e) =>
      ledger.eventOf(e).occurredOn.toLocalDateTime();

  Future<Ledger?> _read() async => switch (await _ledger.get()) {
    Ok(:final value) => value,
    Err() => null,
  };

  static AiActionOutcome _failed(Failure failure) =>
      AiActionOutcome.rejected(switch (failure.failureCode) {
        FailureCode.giveEntryEmpty => 'amount_or_item_required',
        FailureCode.personNameLength => 'invalid_person',
        FailureCode.targetNotFound => 'not_found',
        _ => 'save_failed',
      });

  static GiftEntry? _entryIn(Ledger? ledger, Object? id) =>
      ledger?.entries.where((e) => e.id == id).firstOrNull;
}

/// 금액 입력을 읽은 것. [ok] 가 false 면 쓸 수 없는 값이다. 0 은 금액 없음.
({bool ok, int? value}) _amountOf(Object? input) {
  if (input == null) return (ok: true, value: null);
  if (input is! num || !input.isFinite || input != input.truncate()) {
    return (ok: false, value: null);
  }
  final value = input.toInt();
  if (value < 0 || '$value'.length > EntryLimits.amountDigits) {
    return (ok: false, value: null);
  }
  return (ok: true, value: writtenAmount(value));
}

/// 한쪽이 다른 쪽을 품는 이름. [key] 는 소문자다.
bool _isSimilar(String name, String key) {
  final other = name.toLowerCase();
  return other.contains(key) || key.contains(other);
}

String? _textOf(Object? input, int max) =>
    input is String ? truncateText(input.trim(), max) : null;

class _GiftList extends AiAction {
  const _GiftList(this._g);

  final GiftActions _g;

  @override
  String get name => GiftActions.listName;

  @override
  bool get readOnly => true;

  @override
  ToolSpec get spec => const ToolSpec(
    name: GiftActions.listName,
    description:
        '주고받기 기록을 새것부터 읽는다. 준 값으로만 거른다. totals 는 거른 기록 전부의 준 것 · 받은 것 합계(원)와 '
        '건수, amountless 는 금액 없이 물건만 적은 건수, types 는 쓸 수 있는 유형이다. person 을 주면 이름이 맞거나 비슷한 사람을 people 로도 준다.',
    parameters: {
      'type': 'object',
      'properties': {
        'person': {'type': 'string', 'description': '사람 이름의 일부'},
        'person_id': {'type': 'string', 'description': '동명이인일 때 한 사람만'},
        'direction': {
          'type': 'string',
          'enum': ['given', 'received'],
          'description': 'given = 사용자가 준 것, received = 받은 것',
        },
        'type': {'type': 'string', 'description': GiftActions._typeDescription},
        'query': {'type': 'string', 'description': '물건 · 메모 · 행사 이름에서 찾을 말'},
        'from': {'type': 'string', 'description': '행사 날짜 시작 YYYY-MM-DD'},
        'to': {'type': 'string', 'description': '행사 날짜 끝 YYYY-MM-DD(포함)'},
      },
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final ledger = await _g._read();
    if (ledger == null) return const AiActionOutcome.rejected('read_failed');

    final direction = GiftActions._directionOf(input['direction']);
    if (input['direction'] != null && direction == null) {
      return const AiActionOutcome.rejected('invalid_direction');
    }
    final type = GiftActions._typeOf(ledger, input['type']);
    if (input['type'] != null && type == null) {
      return const AiActionOutcome.rejected('unknown_type');
    }
    final from = parseToolDate(input['from']);
    final to = parseToolDate(input['to']);
    if ((input['from'] != null && from == null) ||
        (input['to'] != null && to == null)) {
      return const AiActionOutcome.rejected('invalid_date');
    }

    String key(String name) => switch (input[name]) {
      final String text => text.trim().toLowerCase(),
      _ => '',
    };
    final person = key('person');
    final personId = input['person_id'];
    final query = key('query');
    final people = [
      for (final p in ledger.people)
        if ((personId == null || p.id == personId) &&
            p.name.toLowerCase().contains(person))
          p,
    ];
    final ids = {for (final p in people) p.id};

    bool matches(GiftEntry e) {
      final event = ledger.eventOf(e);
      final day = event.occurredOn.toLocalDateTime();
      return ids.contains(e.personId) &&
          (direction == null || e.direction == direction) &&
          (type == null || event.typeId == type.id) &&
          (from == null || !day.isBefore(from)) &&
          (to == null || !day.isAfter(to)) &&
          (query.isEmpty ||
              [e.item, e.memo, event.title].nonNulls.any(
                (text) => text.toLowerCase().contains(query),
              ));
    }

    final found = [
      for (final e in ledger.entries)
        if (matches(e)) e,
    ]..sort((a, b) {
      final byDate = ledger
          .eventOf(b)
          .occurredOn
          .compareTo(ledger.eventOf(a).occurredOn);
      return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
    });
    final tally = tallyOf(found);
    Map<String, Object?> side(Side s) => {
      'amount': s.amount,
      'entries': s.entries,
      'amountless': s.items,
    };
    return AiActionOutcome.done({
      'entries': [
        for (final e in found.take(GiftActions.maxListItems))
          GiftActions._echo(ledger, e),
      ],
      if (found.length > GiftActions.maxListItems) 'truncated': true,
      'totals': {'given': side(tally.given), 'received': side(tally.received)},
      if (person.isNotEmpty || personId != null)
        'people': [
          // "김민수" 로 찾아도 "민수" 로 적어 둔 사람을 보인다.
          for (final p
              in ledger.people
                  .where(
                    (p) => personId == null
                        ? _isSimilar(p.name, person)
                        : p.id == personId,
                  )
                  .take(GiftActions.maxPeople))
            {'person_id': p.id, 'name': p.name},
        ],
      'types': [for (final t in ledger.types) GiftActions._typeKey(t)],
    });
  }
}

class _GiftCreate extends AiAction {
  const _GiftCreate(this._g);

  final GiftActions _g;

  @override
  String get name => GiftActions.createName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: GiftActions.createName,
    description:
        '주거나 받은 것 한 건을 바로 적는다(사용자는 결과 카드에서 되돌릴 수 있다). 처음 나온 사람과 행사는 함께 '
        '만들어지고, 같은 행사가 이미 있으면 거기에 붙는다 — 결과의 date 는 붙은 행사의 날짜다. amount 와 item '
        '가운데 하나는 있어야 한다.',
    parameters: {
      'type': 'object',
      'properties': {
        'person': {'type': 'string', 'description': '상대 이름. person_id 를 주면 빼기'},
        'person_id': {'type': 'string', 'description': 'gift_list 가 준 person_id'},
        'new_person': {
          'type': 'boolean',
          'description': '비슷한 이름이 있어도 새 사람으로 — 사용자가 다른 사람이라고 했을 때만 참',
        },
        'direction': {
          'type': 'string',
          'enum': ['given', 'received'],
          'description': 'given = 사용자가 준 것, received = 받은 것',
        },
        'type': {'type': 'string', 'description': GiftActions._typeDescription},
        'amount': {'type': 'integer', 'description': '원. 5만 원이면 50000'},
        'item': {'type': 'string', 'description': '물건. 돈이면 빼기'},
        'memo': {'type': 'string', 'description': '사용자가 덧붙인 말. 없으면 빼기'},
        'date': {
          'type': 'string',
          'description': '행사 날짜 YYYY-MM-DD. 말하지 않았으면 빼기(오늘)',
        },
      },
      'required': ['direction', 'type'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final direction = GiftActions._directionOf(input['direction']);
    if (direction == null) {
      return const AiActionOutcome.rejected('invalid_direction');
    }
    final amount = _amountOf(input['amount']);
    if (!amount.ok) return const AiActionOutcome.rejected('invalid_amount');
    final dateInput = input['date'];
    final date = dateInput == null
        ? _g._clock.now()
        : parseToolDate(dateInput);
    if (date == null) return const AiActionOutcome.rejected('invalid_date');

    final before = await _g._read();
    if (before == null) return const AiActionOutcome.rejected('read_failed');
    final type = GiftActions._typeOf(before, input['type']);
    if (type == null) return const AiActionOutcome.rejected('unknown_type');
    final (:person, :error) = _personOf(before, input);
    if (person == null) return AiActionOutcome.rejected(error!);

    final saved = await _g._ledger.saveEntry(
      EntryDraft(
        person: person,
        direction: direction,
        typeId: type.id,
        amount: amount.value,
        item: _textOf(input['item'], EntryLimits.item) ?? '',
        memo: _textOf(input['memo'], EntryLimits.memo) ?? '',
        event: EventChoice.auto(CalendarDate.fromDateTime(date)),
      ),
    );
    final String id;
    switch (saved) {
      case Err(:final failure):
        return GiftActions._failed(failure);
      case Ok(:final value):
        id = value.id;
    }
    // 저장된 그대로를 다시 읽는다 — 되돌릴 때 그사이 고쳤는지 견준다.
    final after = await _g._read();
    final entry = GiftActions._entryIn(after, id);
    if (after == null || entry == null) {
      return const AiActionOutcome.rejected('read_failed');
    }
    final newPerson = person is NamedPerson ? after.personOf(entry) : null;
    return AiActionOutcome.done(
      GiftActions._echo(after, entry),
      receipt: AiActionReceipt(
        area: AiActionArea.gift,
        verb: direction == Direction.given
            ? AiActionVerb.given
            : AiActionVerb.received,
        title: GiftActions._title(after, entry),
        when: GiftActions._day(after, entry),
        allDay: true,
        undo: () => _undo(entry, newPerson),
      ),
    );
  }

  /// 기록을 지우고, 함께 만든 사람도 그 기록에만 쓰였으면 지운다. 그사이 고쳤으면 두고 false.
  Future<bool> _undo(GiftEntry entry, Person? newPerson) async {
    if (GiftActions._entryIn(await _g._read(), entry.id) != entry) return false;
    if (await _g._ledger.deleteEntry(entry.id) is Err) return false;
    final left = await _g._read();
    if (newPerson != null &&
        left != null &&
        left.people.contains(newPerson) &&
        !left.entries.any((e) => e.personId == newPerson.id) &&
        !left.events.any((e) => e.ownerPersonId == newPerson.id)) {
      // 남길 행사가 없어 이름을 굳힐 일도 없다.
      await _g._ledger.deletePerson(newPerson.id, titleOf: (e) => e.title ?? '');
    }
    return true;
  }

  /// 같은 이름이 하나면 그 사람. 이름이 겹치거나 비슷한 사람("민수" · "김민수")이 있으면 새로 만들지 않고
  /// 까닭을 준다 — 한 사람의 준 것과 받은 것이 둘로 갈리지 않게.
  static ({PersonRef? person, String? error}) _personOf(
    Ledger ledger,
    Map<String, Object?> input,
  ) {
    if (input['person_id'] case final id?) {
      final known = ledger.people.where((p) => p.id == id).firstOrNull;
      return known == null
          ? (person: null, error: 'person_not_found')
          : (person: PersonRef.existing(known), error: null);
    }
    final nameInput = input['person'];
    final name = nameInput is String ? nameInput.trim() : '';
    if (name.isEmpty) return (person: null, error: 'person_required');
    if (input['new_person'] == true) {
      return (person: PersonRef.named(name), error: null);
    }
    final key = name.toLowerCase();
    final same = [
      for (final p in ledger.people)
        if (p.name.toLowerCase() == key) p,
    ];
    if (same.length > 1) return (person: null, error: 'ambiguous_person');
    if (same.length == 1) {
      return (person: PersonRef.existing(same.single), error: null);
    }
    return ledger.people.any((p) => _isSimilar(p.name, key))
        ? (person: null, error: 'similar_person')
        : (person: PersonRef.named(name), error: null);
  }
}

class _GiftUpdate extends AiAction {
  const _GiftUpdate(this._g);

  final GiftActions _g;

  @override
  String get name => GiftActions.updateName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: GiftActions.updateName,
    description:
        '주고받은 기록 한 건을 고친다. 준 값만 바꾸고 바로 저장한다. 날짜와 사람은 바꿀 수 없다 — 날짜는 행사 '
        '화면에서, 사람이 틀렸으면 지우고 다시 적는다.',
    parameters: {
      'type': 'object',
      'properties': {
        'entry_id': {'type': 'string', 'description': 'gift_list 가 준 entry_id'},
        'direction': {
          'type': 'string',
          'enum': ['given', 'received'],
        },
        'type': {'type': 'string', 'description': GiftActions._typeDescription},
        'amount': {'type': 'integer', 'description': '새 금액(원). 0 이면 금액을 지운다'},
        'item': {'type': 'string', 'description': '새 물건(빈 글이면 지운다)'},
        'memo': {'type': 'string', 'description': '새 메모(빈 글이면 지운다)'},
      },
      'required': ['entry_id'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final ledger = await _g._read();
    if (ledger == null) return const AiActionOutcome.rejected('read_failed');
    final before = GiftActions._entryIn(ledger, input['entry_id']);
    if (before == null) return const AiActionOutcome.rejected('not_found');
    final event = ledger.eventOf(before);

    final direction = input['direction'] == null
        ? before.direction
        : GiftActions._directionOf(input['direction']);
    if (direction == null) {
      return const AiActionOutcome.rejected('invalid_direction');
    }
    final type = input['type'] == null
        ? ledger.typeOf(event)
        : GiftActions._typeOf(ledger, input['type']);
    if (type == null) return const AiActionOutcome.rejected('unknown_type');
    final amountInput = _amountOf(input['amount']);
    if (!amountInput.ok) return const AiActionOutcome.rejected('invalid_amount');
    final amount = input['amount'] == null ? before.amount : amountInput.value;
    final item = _textOf(input['item'], EntryLimits.item) ?? before.item ?? '';
    final memo = _textOf(input['memo'], EntryLimits.memo) ?? before.memo ?? '';

    final moves = direction != before.direction || type.id != event.typeId;
    if (!moves &&
        amount == before.amount &&
        item == (before.item ?? '') &&
        memo == (before.memo ?? '')) {
      return const AiActionOutcome.rejected('no_change');
    }
    final saved = await _g._ledger.saveEntry(
      EntryDraft(
        id: before.id,
        person: PersonRef.existing(ledger.personOf(before)),
        direction: direction,
        typeId: type.id,
        amount: amount,
        item: item,
        memo: memo,
        // 유형 · 방향이 바뀌면 화면처럼 같은 날짜로 맞는 행사를 다시 찾는다.
        event: moves
            ? EventChoice.auto(event.occurredOn)
            : EventChoice.existing(event.id),
      ),
    );
    if (saved case Err(:final failure)) return GiftActions._failed(failure);
    final changed = await _g._read();
    final after = GiftActions._entryIn(changed, before.id);
    if (changed == null || after == null) {
      return const AiActionOutcome.rejected('read_failed');
    }
    return AiActionOutcome.done(
      GiftActions._echo(changed, after),
      receipt: AiActionReceipt(
        area: AiActionArea.gift,
        verb: AiActionVerb.updated,
        title: GiftActions._title(changed, after),
        when: GiftActions._day(changed, after),
        allDay: true,
        undo: () async {
          final now = GiftActions._entryIn(await _g._read(), before.id);
          if (now != after) return false;
          return await _g._ledger.restoreEntry(before, event) is Ok;
        },
      ),
    );
  }
}

class _GiftDelete extends AiAction {
  const _GiftDelete(this._g);

  final GiftActions _g;

  @override
  String get name => GiftActions.deleteName;

  @override
  ToolSpec get spec => const ToolSpec(
    name: GiftActions.deleteName,
    description:
        '주고받은 기록을 지운다(여러 건 가능). 사용자가 화면의 확인 카드에서 [지우기]를 눌러야 지워진다 — 결과가 '
        'declined_by_user 면 지우지 않은 것이다.',
    parameters: {
      'type': 'object',
      'properties': {
        'entry_ids': {
          'type': 'array',
          'items': {'type': 'string'},
          'description':
              'gift_list 가 준 entry_id 들(1~${GiftActions.maxDelete}개)',
        },
      },
      'required': ['entry_ids'],
    },
  );

  @override
  Future<AiActionOutcome> perform(Map<String, Object?> input) async {
    final ids = input['entry_ids'];
    if (ids is! List || ids.isEmpty || ids.length > GiftActions.maxDelete) {
      return const AiActionOutcome.rejected('invalid_ids');
    }
    final shown = await _g._read();
    if (shown == null) return const AiActionOutcome.rejected('read_failed');
    final targets = [
      for (final e in shown.entries)
        if (ids.contains(e.id)) e,
    ];
    if (targets.isEmpty) return const AiActionOutcome.rejected('not_found');
    return AiActionOutcome.confirm(
      AiActionPreview(
        area: AiActionArea.gift,
        verb: AiActionVerb.deleted,
        titles: [
          for (final e in targets.take(GiftActions.previewTitles))
            '${GiftActions._title(shown, e)} · ${shown.eventOf(e).occurredOn}',
        ],
        count: targets.length,
      ),
      () => _delete({for (final e in targets) e.id}),
    );
  }

  Future<AiActionOutcome> _delete(Set<String> ids) async {
    // 확인을 기다리는 사이 바뀌었을 수 있어 지우기 직전 모습을 되돌리기에 쓴다.
    final ledger = await _g._read();
    if (ledger == null) return const AiActionOutcome.rejected('read_failed');
    final removed = <({GiftEntry entry, GiftEvent event})>[];
    for (final e in ledger.entries) {
      if (!ids.contains(e.id)) continue;
      if (await _g._ledger.deleteEntry(e.id) is Ok) {
        removed.add((entry: e, event: ledger.eventOf(e)));
      }
    }
    if (removed.isEmpty) return const AiActionOutcome.rejected('not_found');
    final first = removed.first.entry;
    return AiActionOutcome.done(
      {
        'deleted': [for (final r in removed) GiftActions._title(ledger, r.entry)],
        if (removed.length < ids.length) 'missing': ids.length - removed.length,
      },
      receipt: AiActionReceipt(
        area: AiActionArea.gift,
        verb: AiActionVerb.deleted,
        title: GiftActions._title(ledger, first),
        count: removed.length,
        when: removed.length == 1 ? GiftActions._day(ledger, first) : null,
        allDay: true,
        undo: () async {
          var all = true;
          for (final (:entry, :event) in removed) {
            if (await _g._ledger.restoreEntry(entry, event) is Err) all = false;
          }
          return all;
        },
      ),
    );
  }
}
