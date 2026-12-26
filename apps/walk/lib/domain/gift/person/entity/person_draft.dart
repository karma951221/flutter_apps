import 'package:freezed_annotation/freezed_annotation.dart';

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

  const PersonDraft({this.id, this.name = '', this.phone = ''});
}
