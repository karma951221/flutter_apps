import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/gift/common/calendar_date.dart';
import '../../../../domain/gift/ledger/entity/entry_draft.dart';
import '../../../../domain/gift/ledger/entity/event_choice.dart';
import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../../../domain/gift/ledger/entity/gift_entry.dart';
import '../../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/entity/person_ref.dart';
import '../../../../domain/gift/ledger/policy/comparison.dart';
import '../../../../domain/gift/ledger/policy/event_matching.dart';
import '../../../../domain/gift/ledger/repository/last_event_type_store.dart';
import '../../../../domain/gift/ledger/usecase/ledger_use_case.dart';
import '../../../../domain/gift/record/entity/direction.dart';
import '../../common/loadable.dart';

part 'entry_edit_cubit.freezed.dart';

/// 글로 적는 칸(금액 · 물건 · 메모)은 화면이 갖고, 고르는 것만 여기 둔다.
///
/// 적는 사이 고른 사람 · 유형 · 행사가 지워질 수 있어 [ledger] 에서 찾을 때는 늘 없을 수 있다고 본다.
@freezed
class EntryEditState with _$EntryEditState {
  /// 읽은 뒤에야 폼을 보인다.
  @override
  final Loadable<Ledger> ledger;

  /// 고치는 기록. 새 기록이면 null.
  @override
  final GiftEntry? original;

  /// 행사 상세에서 열었다. 유형과 행사를 바꾸지 않는다.
  @override
  final bool isEventFixed;
  @override
  final Direction direction;
  @override
  final PersonRef? person;
  @override
  final String typeId;
  @override
  final EventChoice event;
  @override
  final CalendarDate today;
  @override
  final bool isSaving;

  /// "저장하고 계속 추가"로 이번에 적은 사람.
  @override
  final Set<String> savedPersonIds;

  const EntryEditState({
    this.ledger = const Loading(),
    this.original,
    this.isEventFixed = false,
    this.direction = Direction.given,
    this.person,
    this.typeId = BuiltinEventTypes.wedding,
    required this.event,
    required this.today,
    this.isSaving = false,
    this.savedPersonIds = const {},
  });

  List<EventType> get types => ledger.valueOrNull?.types ?? const [];

  EventType? get type => types.where((t) => t.id == typeId).firstOrNull;

  /// 이미 저장된 사람의 id. 새 사람은 지난 기록이 없는 사람으로 본다.
  String? get personId => switch (person) {
    ExistingPerson(:final person) => person.id,
    ContactPerson(:final fillPersonId) => fillPersonId,
    NamedPerson() || null => null,
  };

  String? get personName => switch (person) {
    ExistingPerson(:final person) =>
      ledger.valueOrNull?.people
              .where((p) => p.id == person.id)
              .firstOrNull
              ?.name ??
          person.name,
    ContactPerson(:final name) || NamedPerson(:final name) => name,
    null => null,
  };

  /// 아직 id 가 없는 사람끼리도 바뀌었는지 가릴 수 있는 값.
  String? get _personKey => switch (person) {
    ContactPerson(:final name, :final phone, fillPersonId: null) =>
      'contact:$name:$phone',
    NamedPerson(:final name) => 'named:$name',
    _ => personId,
  };

  /// 이 기록이 붙을 저장된 행사. 새로 만들거나 고른 행사가 지워졌으면 null.
  GiftEvent? get savedEvent {
    final events = ledger.valueOrNull?.events ?? const <GiftEvent>[];
    return switch (event) {
      AutoEvent(:final date) => findMatchingEvent(
        events,
        direction: direction,
        personId: personId,
        typeId: typeId,
        date: date,
      ),
      ExistingEvent(:final eventId) =>
        events.where((e) => e.id == eventId).firstOrNull,
      NewEvent() => null,
    };
  }

  /// 행사 줄에 보일 행사. 새로 만들 것이면 저장했을 때의 모습이다.
  /// 고른 행사가 지워졌으면 null.
  GiftEvent? get shownEvent =>
      savedEvent ??
      switch (event) {
        ExistingEvent() => null,
        AutoEvent(:final date) => previewEvent(date),
        NewEvent(:final date, :final title) => previewEvent(date, title: title),
      };

  GiftEvent previewEvent(CalendarDate date, {String? title}) {
    final owner = ownerFor(direction, typeId);
    final at = date.toLocalDateTime();
    return GiftEvent(
      id: '',
      typeId: typeId,
      owner: owner,
      ownerPersonId: owner == EventOwner.person ? _personKey : null,
      title: title,
      occurredOn: date,
      createdAt: at,
      updatedAt: at,
    );
  }

  /// [e] 의 이름을 만들 때 쓸 주인 이름.
  String? ownerNameOf(GiftEvent e) =>
      e.id.isEmpty ? personName : ledger.valueOrNull?.ownerOf(e)?.name;

  /// 행사를 다시 찾거나 새로 만들 때 시작할 날짜.
  CalendarDate get baseDate => switch (event) {
    AutoEvent(:final date) || NewEvent(:final date) => date,
    ExistingEvent() => savedEvent?.occurredOn ?? today,
  };

  /// 고른 사람과 반대 방향으로 주고받은 같은 유형의 기록.
  Counterpart? get counterpart => switch ((ledger.valueOrNull, personId)) {
    (final ledger?, final personId?) => counterpartOf(
      ledger,
      personId: personId,
      direction: direction,
      typeId: typeId,
      excludeEntryId: original?.id,
    ),
    _ => null,
  };
}

class EntryEditCubit extends Cubit<EntryEditState>
    with StreamSubscriptions<EntryEditState> {
  EntryEditCubit(
    this._ledger,
    this._lastType,
    Clock clock, {
    this.entryId,
    this.personId,
    this.eventId,
  }) : assert(entryId == null || (personId == null && eventId == null)),
       super(_initial(CalendarDate.fromDateTime(clock.now()))) {
    load();
  }

  static EntryEditState _initial(CalendarDate today) =>
      EntryEditState(event: EventChoice.auto(today), today: today);

  final LedgerUseCase _ledger;
  final LastEventTypeStore _lastType;

  /// 고칠 기록.
  final String? entryId;

  /// 비교 화면에서 열었을 때 미리 고른 사람.
  final String? personId;

  /// 행사 상세에서 열었을 때 기록을 붙일 행사.
  final String? eventId;

  static const _notFound = Failure.notFound(
    failureCode: FailureCode.targetNotFound,
  );

  /// 열었을 때의 선택. 버리기를 확인할지 견준다.
  late EntryEditState _opened = state;

  bool get hasChanges =>
      state.direction != _opened.direction ||
      state.person != _opened.person ||
      state.typeId != _opened.typeId ||
      state.event != _opened.event;

  Future<void> load() async {
    cancelSubscriptions();
    emit(state.copyWith(ledger: const Loading()));
    final result = await _ledger.get();
    if (isClosed) return;
    final loaded = switch (result) {
      Ok(:final value) => _open(value),
      Err(:final failure) => state.copyWith(ledger: LoadFailed(failure)),
    };
    _opened = loaded;
    emit(loaded);
    if (loaded.ledger is! Loaded) return;
    listenTo(
      _ledger.watch(),
      (result) =>
          emit(state.copyWith(ledger: nextLoadable(state.ledger, result))),
    );
  }

  EntryEditState _open(Ledger ledger) {
    final base = _initial(state.today).copyWith(ledger: Loaded(ledger));
    final missing = base.copyWith(ledger: const LoadFailed(_notFound));
    PersonRef? personOf(String? id) {
      final person = ledger.people.where((p) => p.id == id).firstOrNull;
      return person == null ? null : PersonRef.existing(person);
    }

    if (entryId case final id?) {
      final entry = ledger.entries.where((e) => e.id == id).firstOrNull;
      if (entry == null) return missing;
      return base.copyWith(
        original: entry,
        direction: entry.direction,
        person: personOf(entry.personId),
        typeId: ledger.eventOf(entry).typeId,
        event: EventChoice.existing(entry.eventId),
      );
    }

    final person = personOf(personId);
    if (personId != null && person == null) return missing;
    if (eventId case final id?) {
      final event = ledger.events.where((e) => e.id == id).firstOrNull;
      if (event == null) return missing;
      return base.copyWith(
        isEventFixed: true,
        direction: event.owner == EventOwner.me
            ? Direction.received
            : Direction.given,
        person: person,
        typeId: event.typeId,
        event: EventChoice.existing(id),
      );
    }
    final last = _lastType.lastTypeId;
    return base.copyWith(
      person: person,
      typeId: ledger.types.any((t) => t.id == last)
          ? last!
          : BuiltinEventTypes.wedding,
    );
  }

  void selectDirection(Direction direction) =>
      _select(state.copyWith(direction: direction));

  void selectPerson(PersonRef person) =>
      _select(state.copyWith(person: person));

  void selectType(String typeId) => _select(state.copyWith(typeId: typeId));

  void selectEvent(EventChoice event) => emit(state.copyWith(event: event));

  /// 고른 행사가 바뀐 선택과 맞지 않으면 풀고 다시 찾는다.
  void _select(EntryEditState next) {
    if (state.isEventFixed) return emit(next);
    final typeOrDirectionChanged =
        next.typeId != state.typeId || next.direction != state.direction;
    // 지워진 행사는 주인을 알 수 없고 붙어 있을 까닭도 없다. 무엇이든 바꾸면 다시 찾는다.
    final isGone = state.event is ExistingEvent && state.savedEvent == null;
    final changed =
        typeOrDirectionChanged || next._personKey != state._personKey;
    emit(
      next.copyWith(
        event: isGone && changed
            ? EventChoice.auto(state.baseDate)
            : choiceAfterChange(
                state.event,
                currentEvent: state.shownEvent,
                typeOrDirectionChanged: typeOrDirectionChanged,
                previousPersonId: state._personKey,
                personId: next._personKey,
              ),
      ),
    );
  }

  /// 새 유형을 만들고 바로 고른다. [shownNames] 는 기본 유형의 지금 언어 이름.
  Future<Result<EventType>> addType(
    String name, {
    required List<String> shownNames,
  }) async {
    final result = await _ledger.addType(name, shownNames: shownNames);
    if (result case Ok(:final value) when !isClosed) {
      // 흐름이 알려 오기 전에도 고른 유형이 칩에 있어야 한다.
      if (state.ledger case Loaded(
        value: final ledger,
      ) when !ledger.types.any((t) => t.id == value.id)) {
        emit(
          state.copyWith(
            ledger: Loaded(ledger.copyWith(types: [...ledger.types, value])),
          ),
        );
      }
      selectType(value.id);
    }
    return result;
  }

  /// 저장 중에 또 부르면 null. [keepAdding] 이면 성공한 뒤 사람만 비운다.
  Future<Result<GiftEntry>?> save({
    required int? amount,
    required String item,
    required String memo,
    bool keepAdding = false,
  }) async {
    if (state.isSaving) return null;
    emit(state.copyWith(isSaving: true));
    final result = await _ledger.saveEntry(
      EntryDraft(
        id: entryId,
        person: state.person,
        direction: state.direction,
        typeId: state.typeId,
        amount: amount,
        item: item,
        memo: memo,
        event: state.event,
      ),
    );
    if (result is Ok && entryId == null) {
      unawaited(_lastType.setLastTypeId(state.typeId));
    }
    if (isClosed) return result;
    switch (result) {
      case Ok(:final value) when keepAdding:
        _opened = state.copyWith(
          isSaving: false,
          person: null,
          savedPersonIds: {...state.savedPersonIds, value.personId},
        );
        emit(_opened);
      case Ok():
        // 곧 닫힌다. 풀어 두면 닫히는 동안 또 저장할 수 있다.
        break;
      case Err():
        emit(state.copyWith(isSaving: false));
    }
    return result;
  }

  Future<Result<void>> delete() => _ledger.deleteEntry(entryId!);
}
