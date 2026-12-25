import 'package:freezed_annotation/freezed_annotation.dart';

import 'person.dart';

part 'import_result.freezed.dart';

@freezed
class ImportResult with _$ImportResult {
  @override
  final List<Person> people;

  /// 번호가 겹쳐 건너뛴 수.
  @override
  final int skipped;

  const ImportResult({required this.people, required this.skipped});
}
