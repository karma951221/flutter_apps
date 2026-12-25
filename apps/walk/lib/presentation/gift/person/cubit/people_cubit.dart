import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/entity/relation.dart';
import '../../../../domain/gift/person/policy/person_filter.dart';
import '../../../../domain/gift/person/usecase/person_use_case.dart';
import '../../common/loadable.dart';

part 'people_cubit.freezed.dart';

@freezed
class PeopleState with _$PeopleState {
  @override
  final Loadable<List<Person>> all;
  @override
  final String query;
  @override
  final Relation? relation;

  const PeopleState({
    this.all = const Loading(),
    this.query = '',
    this.relation,
  });

  List<Person> visibleOf(List<Person> people) =>
      filterPeople(people, query: query, relation: relation);
}

/// 사람 목록. 사람 탭과 기록의 사람 고르기가 함께 쓴다.
class PeopleCubit extends Cubit<PeopleState>
    with StreamSubscriptions<PeopleState> {
  PeopleCubit(this._people) : super(const PeopleState()) {
    _listen();
  }

  final PersonUseCase _people;

  void _listen() => listenTo(
    _people.watchAll(),
    (result) => emit(state.copyWith(all: nextLoadable(state.all, result))),
  );

  void retry() {
    cancelSubscriptions();
    emit(state.copyWith(all: const Loading()));
    _listen();
  }

  void search(String query) => emit(state.copyWith(query: query));
  void filterBy(Relation? relation) => emit(state.copyWith(relation: relation));
}
