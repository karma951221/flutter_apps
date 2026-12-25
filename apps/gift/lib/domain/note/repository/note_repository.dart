import 'package:core/core.dart';

import '../entity/note.dart';

/// 목록은 나중에 적은 것부터.
abstract interface class NoteRepository {
  Stream<Result<List<Note>>> watch(String personId);
  Future<Result<List<Note>>> getAll();
  Future<Result<Note?>> findById(String id);
  Future<Result<void>> insert(Note note);

  /// 글과 종류만 바꾼다. 기록과의 연결은 건드리지 않는다.
  Future<Result<void>> update(Note note);
  Future<Result<void>> delete(String id);
}
