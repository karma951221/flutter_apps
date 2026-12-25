import 'package:freezed_annotation/freezed_annotation.dart';

import 'note_kind.dart';

part 'note_draft.freezed.dart';

@freezed
class NoteDraft with _$NoteDraft {
  /// null 이면 새 메모.
  @override
  final String? id;
  @override
  final String personId;
  @override
  final NoteKind kind;
  @override
  final String body;

  const NoteDraft({
    this.id,
    required this.personId,
    required this.kind,
    required this.body,
  });

  static const maxBody = 200;
}
