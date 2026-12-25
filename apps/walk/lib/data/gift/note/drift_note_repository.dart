import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/gift/note/entity/note.dart';
import '../../../domain/gift/note/repository/note_repository.dart';
import '../database/db_result.dart';
import '../database/gift_database.dart';
import '../database/mappers.dart';

@LazySingleton(as: NoteRepository)
class DriftNoteRepository implements NoteRepository {
  DriftNoteRepository(this._db);

  final GiftDatabase _db;

  SimpleSelectStatement<$NotesTable, NoteRow> _ordered() =>
      _db.select(_db.notes)..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ]);

  static List<Note> _toNotes(List<NoteRow> rows) => [
    for (final row in rows) noteFromRow(row),
  ];

  @override
  Stream<Result<List<Note>>> watch(String personId) =>
      (_ordered()..where((t) => t.personId.equals(personId))).watch().toResults(
        _toNotes,
      );

  @override
  Future<Result<List<Note>>> getAll() =>
      guardDb(() async => _toNotes(await _ordered().get()));

  @override
  Future<Result<Note?>> findById(String id) => guardDb(() async {
    final row = await (_db.select(
      _db.notes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : noteFromRow(row);
  });

  /// 적는 사이에 사람이 지워졌으면 외래 키가 막는다.
  @override
  Future<Result<void>> insert(Note note) => guardDb(
    () => _db
        .into(_db.notes)
        .insert(
          NotesCompanion.insert(
            id: note.id,
            personId: note.personId,
            kind: note.kind,
            body: note.body,
            createdAt: note.createdAt,
            updatedAt: note.updatedAt,
          ),
        ),
    onError: (error) => isForeignKeyViolation(error)
        ? const Failure.notFound(failureCode: FailureCode.targetNotFound)
        : null,
  );

  @override
  Future<Result<void>> update(Note note) => guardDb(
    () => (_db.update(_db.notes)..where((t) => t.id.equals(note.id))).write(
      NotesCompanion(
        kind: Value(note.kind),
        body: Value(note.body),
        updatedAt: Value(note.updatedAt),
      ),
    ),
  );

  @override
  Future<Result<void>> delete(String id) => guardDb(
    () => (_db.delete(_db.notes)..where((t) => t.id.equals(id))).go(),
  );
}
