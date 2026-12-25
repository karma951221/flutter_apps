import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/gift/common/calendar_date.dart';
import '../../../../domain/gift/note/entity/note.dart';
import '../../../../domain/gift/note/usecase/note_use_case.dart';
import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/usecase/person_use_case.dart';
import '../../../../domain/gift/record/entity/builtin_record_types.dart';
import '../../../../domain/gift/record/entity/direction.dart';
import '../../../../domain/gift/record/entity/gift_record.dart';
import '../../../../domain/gift/record/entity/record_draft.dart';
import '../../../../domain/gift/record/entity/record_type.dart';
import '../../../../domain/gift/record/usecase/record_use_case.dart';
import '../../common/loadable.dart';

part 'record_edit_cubit.freezed.dart';

/// 글로 적는 칸(이름 · 금액 · 계기 · 메모)은 화면이 갖고, 고르는 것만 여기 둔다.
@freezed
class RecordEditState with _$RecordEditState {
  /// 고칠 기록. 새 기록이면 null 을 읽은 것으로 둔다.
  @override
  final Loadable<GiftRecord?> initial;

  /// "선물했어요"로 열었을 때, 기록이 될 아이디어.
  @override
  final Note? idea;
  @override
  final List<RecordType> types;
  @override
  final Direction direction;
  @override
  final Person? person;
  @override
  final String typeId;
  @override
  final CalendarDate occurredOn;
  @override
  final bool isSaving;

  /// "저장하고 계속 추가"로 이번에 적은 수.
  @override
  final int savedCount;

  const RecordEditState({
    this.initial = const Loading(),
    this.idea,
    this.types = const [],
    this.direction = Direction.given,
    this.person,
    this.typeId = '',
    required this.occurredOn,
    this.isSaving = false,
    this.savedCount = 0,
  });

  RecordType? get type => types.where((t) => t.id == typeId).firstOrNull;

  /// 숨긴 유형은 빼되, 고치는 기록이 원래 쓰던 유형과 아이디어가 될 "선물"은 남긴다.
  List<RecordType> get selectableTypes => [
    for (final t in types)
      if (!t.isHidden ||
          t.id == initial.valueOrNull?.typeId ||
          (idea != null && t.id == BuiltinRecordTypes.gift))
        t,
  ];
}

class RecordEditCubit extends Cubit<RecordEditState>
    with StreamSubscriptions<RecordEditState> {
  RecordEditCubit(
    this._records,
    this._people,
    this._notes,
    Clock clock, {
    this.recordId,
    this.personId,
    this.ideaId,
  }) : assert(recordId == null || ideaId == null),
       super(
         RecordEditState(occurredOn: CalendarDate.fromDateTime(clock.now())),
       ) {
    load();
  }

  final RecordUseCase _records;
  final PersonUseCase _people;
  final NoteUseCase _notes;
  final String? recordId;

  /// 사람 상세에서 열었을 때 미리 고른 사람.
  final String? personId;

  /// 기록으로 바꿀 아이디어. 사람은 그 아이디어의 사람으로 정해져 있다.
  final String? ideaId;

  static const _notFound = Failure.notFound(
    failureCode: FailureCode.targetNotFound,
  );

  Future<void> load() async {
    cancelSubscriptions();
    emit(state.copyWith(initial: const Loading()));

    GiftRecord? record;
    if (recordId case final id?) {
      switch (await _records.get(id)) {
        case Ok(:final value?):
          record = value;
        case Ok():
          return _fail(_notFound);
        case Err(:final failure):
          return _fail(failure);
      }
    }
    Note? idea;
    if (ideaId case final id?) {
      switch (await _notes.get(id)) {
        case Ok(:final value?) when value.isOpenIdea:
          idea = value;
        case Ok():
          return _fail(_notFound);
        case Err(:final failure):
          return _fail(failure);
      }
    }
    Person? person;
    if (record?.personId ?? idea?.personId ?? personId case final id?) {
      switch (await _people.get(id)) {
        case Ok(:final value):
          person = value;
        case Err(:final failure):
          return _fail(failure);
      }
    }
    final types = await _records.getTypes();
    if (isClosed) return;
    switch (types) {
      case Err(:final failure):
        return _fail(failure);
      case Ok(:final value):
        emit(
          state.copyWith(
            initial: Loaded(record),
            idea: idea,
            types: value,
            person: person,
            direction: record?.direction ?? state.direction,
            typeId:
                record?.typeId ??
                (idea == null
                    ? value.firstWhere((t) => !t.isHidden).id
                    : BuiltinRecordTypes.gift),
            occurredOn: record?.occurredOn ?? state.occurredOn,
          ),
        );
    }
    listenTo(_records.watchTypes(), (result) {
      if (result case Ok(:final value)) emit(state.copyWith(types: value));
    });
  }

  void _fail(Failure failure) {
    if (!isClosed) emit(state.copyWith(initial: LoadFailed(failure)));
  }

  void selectDirection(Direction direction) =>
      emit(state.copyWith(direction: direction));
  void selectType(String typeId) => emit(state.copyWith(typeId: typeId));
  void selectDate(CalendarDate date) => emit(state.copyWith(occurredOn: date));

  /// 만든 기록과 아이디어의 사람은 바꾸지 않는다.
  void selectPerson(Person person) {
    if (recordId != null || ideaId != null) return;
    emit(state.copyWith(person: person));
  }

  /// 새 유형을 만들고 바로 고른다.
  Future<Result<RecordType>> addType(
    String name, {
    required bool isCash,
  }) async {
    final result = await _records.addType(name, isCash: isCash);
    if (result case Ok(:final value) when !isClosed) {
      emit(
        state.copyWith(
          types: [
            for (final t in state.types)
              if (t.id != value.id) t,
            value,
          ],
          typeId: value.id,
        ),
      );
    }
    return result;
  }

  /// 저장 중에 또 부르면 null. [keepAdding] 이면 성공한 뒤 사람만 비운다.
  Future<Result<GiftRecord>?> save({
    required String title,
    required int? amount,
    required String reason,
    required String memo,
    bool keepAdding = false,
  }) async {
    if (state.isSaving) return null;
    emit(state.copyWith(isSaving: true));
    final draft = RecordDraft(
      id: recordId,
      personId: state.person?.id,
      direction: state.direction,
      typeId: state.typeId,
      title: title,
      amount: amount,
      occurredOn: state.occurredOn,
      reason: reason,
      memo: memo,
    );
    final result = await switch (ideaId) {
      null => _records.save(draft),
      final id => _records.saveFromIdea(id, draft),
    };
    if (isClosed) return result;
    if (result is Ok && keepAdding) {
      emit(
        state.copyWith(
          isSaving: false,
          person: null,
          savedCount: state.savedCount + 1,
        ),
      );
    } else {
      emit(state.copyWith(isSaving: false));
    }
    return result;
  }

  Future<Result<void>> delete() => _records.delete(recordId!);
}
