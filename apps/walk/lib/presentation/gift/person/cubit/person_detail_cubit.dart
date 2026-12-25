import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/usecase/person_use_case.dart';
import '../../../../domain/gift/record/entity/record_entry.dart';
import '../../../../domain/gift/record/usecase/record_use_case.dart';
import '../../common/loadable.dart';

part 'person_detail_cubit.freezed.dart';

@freezed
class PersonDetailState with _$PersonDetailState {
  /// 읽었는데 null 이면 지워진 사람이다.
  @override
  final Loadable<Person?> person;
  @override
  final Loadable<List<RecordEntry>> records;

  const PersonDetailState({
    this.person = const Loading(),
    this.records = const Loading(),
  });
}

class PersonDetailCubit extends Cubit<PersonDetailState>
    with StreamSubscriptions<PersonDetailState> {
  PersonDetailCubit(this._people, this._records, this.personId)
    : super(const PersonDetailState()) {
    _listen();
  }

  final PersonUseCase _people;
  final RecordUseCase _records;
  final String personId;

  void _listen() {
    listenTo(
      _people.watchById(personId),
      (r) => emit(state.copyWith(person: nextLoadable(state.person, r))),
    );
    listenTo(
      _records.watchEntries(personId: personId),
      (r) => emit(state.copyWith(records: nextLoadable(state.records, r))),
    );
  }

  void retry() {
    cancelSubscriptions();
    emit(const PersonDetailState());
    _listen();
  }

  /// 지우기 전에 함께 지워질 기록 수를 알린다.
  Future<Result<int>> recordCount() => _people.recordCount(personId);
  Future<Result<void>> delete() => _people.delete(personId);
}
