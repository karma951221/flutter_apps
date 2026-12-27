import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/gift/common/calendar_date.dart';
import '../../../../domain/gift/ledger/entity/event_draft.dart';
import '../../../../domain/gift/ledger/entity/event_type.dart';
import '../../../../domain/gift/ledger/entity/gift_event.dart';
import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/entity/person_ref.dart';
import '../../../../domain/gift/ledger/usecase/ledger_use_case.dart';
import '../../common/loadable.dart';
import '../../common/person_ref_name.dart';

part 'event_edit_cubit.freezed.dart';

/// 이름은 화면이 갖고, 고르는 것만 여기 둔다.
@freezed
class EventEditState with _$EventEditState {
  /// 읽은 뒤에야 폼을 보인다. 그 뒤에 바뀐 것은 저장할 때 유스케이스가 가린다.
  @override
  final Loadable<Ledger> ledger;

  /// 고치는 행사. 새 행사면 null.
  @override
  final GiftEvent? original;
  @override
  final String typeId;

  /// 명절이 아닌데 [EventOwner.none] 이면 아직 고르지 않은 것이다.
  @override
  final EventOwner owner;
  @override
  final PersonRef? ownerPerson;
  @override
  final CalendarDate date;
  @override
  final bool isSaving;

  const EventEditState({
    this.ledger = const Loading(),
    this.original,
    this.typeId = BuiltinEventTypes.wedding,
    this.owner = EventOwner.me,
    this.ownerPerson,
    required this.date,
    this.isSaving = false,
  });

  List<EventType> get types => ledger.valueOrNull?.types ?? const [];

  EventType? get type => types.where((t) => t.id == typeId).firstOrNull;

  bool get needsOwner => !BuiltinEventTypes.isOwnerless(typeId);

  bool get _isOwnerMissing => switch (owner) {
    EventOwner.me => false,
    EventOwner.person => ownerPerson == null,
    EventOwner.none => needsOwner,
  };

  String? get ownerName => ownerPerson?.nameIn(ledger.valueOrNull);

  /// 이름을 비웠을 때의 모습. 자동 이름을 만드는 데 쓴다.
  GiftEvent get untitled {
    final at = date.toLocalDateTime();
    return GiftEvent(
      id: '',
      typeId: typeId,
      // 주인을 아직 모르면 유형만 보이게 한다. 주인 없음으로 두면 명절처럼 달이 붙는다.
      owner: _isOwnerMissing ? EventOwner.person : owner,
      occurredOn: date,
      createdAt: at,
      updatedAt: at,
    );
  }

  /// 기록이 있고 주인을 알아야 이름을 비워 자동 이름으로 둘 수 있다.
  bool get canBeUntitled {
    final id = original?.id;
    if (id == null || _isOwnerMissing) return false;
    return ledger.valueOrNull?.entriesOf(id).isNotEmpty ?? false;
  }
}

class EventEditCubit extends Cubit<EventEditState> {
  EventEditCubit(this._ledger, Clock clock, {this.eventId})
    : super(EventEditState(date: CalendarDate.fromDateTime(clock.now()))) {
    load();
  }

  final LedgerUseCase _ledger;

  /// null 이면 새 행사.
  final String? eventId;

  /// 열었을 때의 선택. 버리기를 확인할지 견준다.
  late EventEditState _opened = state;

  bool get hasChanges =>
      state.typeId != _opened.typeId ||
      state.owner != _opened.owner ||
      // 내 행사로 돌아와도 고른 사람은 남겨 두지만 저장되지는 않는다.
      (state.owner == EventOwner.person &&
          state.ownerPerson != _opened.ownerPerson) ||
      state.date != _opened.date;

  Future<void> load() async {
    emit(state.copyWith(ledger: const Loading()));
    final result = await _ledger.get();
    if (isClosed) return;
    _opened = switch (result) {
      Ok(:final value) => _open(value),
      Err(:final failure) => state.copyWith(ledger: LoadFailed(failure)),
    };
    emit(_opened);
  }

  EventEditState _open(Ledger ledger) {
    final base = state.copyWith(ledger: Loaded(ledger));
    final id = eventId;
    if (id == null) {
      // 처음 고른 유형(결혼)을 지웠으면 맨 앞 유형으로 시작한다.
      if (base.type != null) return base;
      final first = ledger.types.first.id;
      return base.copyWith(
        typeId: first,
        owner: BuiltinEventTypes.isOwnerless(first)
            ? EventOwner.none
            : base.owner,
      );
    }
    final event = ledger.events.where((e) => e.id == id).firstOrNull;
    if (event == null) {
      return state.copyWith(
        ledger: const LoadFailed(
          Failure.notFound(failureCode: FailureCode.targetNotFound),
        ),
      );
    }
    final owner = ledger.ownerOf(event);
    return base.copyWith(
      original: event,
      typeId: event.typeId,
      owner: event.owner,
      ownerPerson: owner == null ? null : PersonRef.existing(owner),
      date: event.occurredOn,
    );
  }

  /// 명절에는 주인이 없으므로 명절로 바꾸면 비운다. 다른 유형으로 돌아가면 다시 고른다.
  void selectType(String typeId) {
    final next = state.copyWith(typeId: typeId);
    emit(
      next.needsOwner
          ? next
          : next.copyWith(owner: EventOwner.none, ownerPerson: null),
    );
  }

  /// 새 유형을 만들고 바로 고른다. [shownNames] 는 기본 유형의 지금 언어 이름.
  Future<Result<EventType>> addType(
    String name, {
    required List<String> shownNames,
  }) async {
    final result = await _ledger.addType(name, shownNames: shownNames);
    if (result case Ok(:final value) when !isClosed) {
      if (state.ledger case Loaded(value: final ledger)) {
        emit(state.copyWith(ledger: Loaded(ledger.withType(value))));
      }
      selectType(value.id);
    }
    return result;
  }

  void selectOwner(EventOwner owner) => emit(state.copyWith(owner: owner));

  void selectOwnerPerson(PersonRef person) =>
      emit(state.copyWith(owner: EventOwner.person, ownerPerson: person));

  void selectDate(CalendarDate date) => emit(state.copyWith(date: date));

  /// 저장 중에 또 부르면 null.
  Future<Result<GiftEvent>?> save({required String title}) async {
    if (state.isSaving) return null;
    emit(state.copyWith(isSaving: true));
    final result = await _ledger.saveEvent(
      EventDraft(
        id: eventId,
        typeId: state.typeId,
        owner: state.owner,
        ownerPerson: state.ownerPerson,
        title: title,
        date: state.date,
      ),
    );
    // 성공하면 곧 닫힌다. 풀어 두면 닫히는 동안 또 저장할 수 있다.
    if (result is Err && !isClosed) emit(state.copyWith(isSaving: false));
    return result;
  }
}
