import 'package:freezed_annotation/freezed_annotation.dart';

import 'note_kind.dart';

part 'note.freezed.dart';

/// 사람별 한 줄 메모.
@freezed
class Note with _$Note {
  @override
  final String id;
  @override
  final String personId;
  @override
  final NoteKind kind;
  @override
  final String body;

  /// 아이디어가 기록이 되면 그 기록. 기록을 지우면 다시 null.
  @override
  final String? recordId;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  const Note({
    required this.id,
    required this.personId,
    required this.kind,
    required this.body,
    this.recordId,
    required this.createdAt,
    required this.updatedAt,
  });

  /// 아직 기록이 되지 않은 아이디어.
  bool get isOpenIdea => kind == NoteKind.idea && recordId == null;
}
