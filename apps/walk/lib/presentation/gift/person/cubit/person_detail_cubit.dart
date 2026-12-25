import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../domain/gift/note/entity/note.dart';
import '../../../../domain/gift/note/entity/note_draft.dart';
import '../../../../domain/gift/note/entity/note_kind.dart';
import '../../../../domain/gift/note/usecase/note_use_case.dart';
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

  /// 기록이 된 아이디어까지 들어 있다. 화면은 [ideasOf] · [tastesOf] 로 거른다.
  @override
  final Loadable<List<Note>> notes;

  const PersonDetailState({
    this.person = const Loading(),
    this.records = const Loading(),
    this.notes = const Loading(),
  });

  static const tasteKinds = [NoteKind.like, NoteKind.dislike, NoteKind.size];

  static List<Note> ideasOf(List<Note> notes) => [
    for (final n in notes)
      if (n.isOpenIdea) n,
  ];

  /// 종류끼리 모은다. 같은 종류 안에서는 나중에 적은 것부터.
  static List<Note> tastesOf(List<Note> notes) => [
    for (final kind in tasteKinds)
      for (final n in notes)
        if (n.kind == kind) n,
  ];
}

class PersonDetailCubit extends Cubit<PersonDetailState>
    with StreamSubscriptions<PersonDetailState> {
  PersonDetailCubit(this._people, this._records, this._notes, this.personId)
    : super(const PersonDetailState()) {
    _listen();
  }

  final PersonUseCase _people;
  final RecordUseCase _records;
  final NoteUseCase _notes;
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
    listenTo(
      _notes.watch(personId),
      (r) => emit(state.copyWith(notes: nextLoadable(state.notes, r))),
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

  /// [id] 가 null 이면 새 메모.
  Future<Result<Note>> saveNote({
    String? id,
    required NoteKind kind,
    required String body,
  }) => _notes.save(
    NoteDraft(id: id, personId: personId, kind: kind, body: body),
  );
  Future<Result<void>> deleteNote(String id) => _notes.delete(id);
}
