import 'package:freezed_annotation/freezed_annotation.dart';

import 'relation.dart';

part 'person_draft.freezed.dart';

@freezed
class PersonDraft with _$PersonDraft {
  /// null 이면 새 사람.
  @override
  final String? id;
  @override
  final String name;

  /// 사용자가 적은 그대로.
  @override
  final String phone;
  @override
  final Relation relation;
  @override
  final String memo;

  const PersonDraft({
    this.id,
    this.name = '',
    this.phone = '',
    this.relation = Relation.other,
    this.memo = '',
  });
}
