import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import '../../common/text.dart';
import '../entity/note.dart';
import '../entity/note_draft.dart';
import '../repository/note_repository.dart';

@lazySingleton
class NoteUseCase {
  const NoteUseCase(this._notes, this._ids, this._clock);

  final NoteRepository _notes;
  final IdGenerator _ids;
  final Clock _clock;

  /// 기록이 된 아이디어까지 준다. 거르는 것은 화면의 일이다.
  Stream<Result<List<Note>>> watch(String personId) => _notes.watch(personId);
  Future<Result<List<Note>>> getAll() => _notes.getAll();
  Future<Result<Note?>> get(String id) => _notes.findById(id);
  Future<Result<void>> delete(String id) => _notes.delete(id);

  Future<Result<Note>> save(NoteDraft draft) async {
    final body = draft.body.trim();
    if (body.isEmpty || textLength(body) > NoteDraft.maxBody) {
      return const Err(
        Failure.validation(failureCode: FailureCode.noteBodyLength),
      );
    }

    final now = _clock.now();
    final Note note;
    final Result<void> saved;
    if (draft.id case final id?) {
      switch (await _notes.findById(id)) {
        case Err(:final failure):
          return Err(failure);
        case Ok(value: null):
          return const Err(
            Failure.notFound(failureCode: FailureCode.targetNotFound),
          );
        case Ok(:final value?):
          note = value.copyWith(kind: draft.kind, body: body, updatedAt: now);
      }
      saved = await _notes.update(note);
    } else {
      note = Note(
        id: _ids.newId(),
        personId: draft.personId,
        kind: draft.kind,
        body: body,
        createdAt: now,
        updatedAt: now,
      );
      saved = await _notes.insert(note);
    }
    return switch (saved) {
      Ok() => Ok(note),
      Err(:final failure) => Err(failure),
    };
  }
}
