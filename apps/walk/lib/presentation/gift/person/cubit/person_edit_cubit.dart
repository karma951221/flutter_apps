import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/gift/person/entity/person.dart';
import '../../../../domain/gift/person/entity/person_draft.dart';
import '../../../../domain/gift/person/usecase/person_use_case.dart';
import '../../common/loadable.dart';

part 'person_edit_cubit.freezed.dart';

@freezed
class PersonEditState with _$PersonEditState {
  /// 고칠 사람.
  @override
  final Loadable<Person> initial;
  @override
  final bool isSaving;

  /// 번호가 겹쳐 저장하지 못했을 때, 그 번호의 사람.
  @override
  final Person? phoneOwner;

  const PersonEditState({
    this.initial = const Loading(),
    this.isSaving = false,
    this.phoneOwner,
  });
}

class PersonEditCubit extends Cubit<PersonEditState> {
  PersonEditCubit(this._people, {required this.personId})
    : super(const PersonEditState()) {
    load();
  }

  final PersonUseCase _people;
  final String personId;

  Future<void> load() async {
    emit(state.copyWith(initial: const Loading()));
    final result = await _people.get(personId);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value?) => state.copyWith(initial: Loaded(value)),
      Ok() => state.copyWith(
        initial: const LoadFailed(
          Failure.notFound(failureCode: FailureCode.targetNotFound),
        ),
      ),
      Err(:final failure) => state.copyWith(initial: LoadFailed(failure)),
    });
  }

  void phoneChanged() {
    if (state.phoneOwner != null) emit(state.copyWith(phoneOwner: null));
  }

  /// 저장 중에 또 부르면 null.
  Future<Result<Person>?> save({
    required String name,
    required String phone,
  }) async {
    if (state.isSaving) return null;
    emit(state.copyWith(isSaving: true, phoneOwner: null));
    final result = await _people.save(
      PersonDraft(id: personId, name: name, phone: phone),
    );
    Person? owner;
    if (result case Err(
      :final failure,
    ) when failure.failureCode == FailureCode.personPhoneTaken) {
      if (await _people.findByPhone(phone) case Ok(:final value)) owner = value;
    }
    if (!isClosed) emit(state.copyWith(isSaving: false, phoneOwner: owner));
    return result;
  }
}
