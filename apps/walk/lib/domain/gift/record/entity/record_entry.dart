import 'package:freezed_annotation/freezed_annotation.dart';

import '../../person/entity/person.dart';
import 'gift_record.dart';
import 'record_type.dart';

part 'record_entry.freezed.dart';

/// 기록에 사람과 유형을 붙인 것. 목록과 내보내기가 함께 쓴다.
@freezed
class RecordEntry with _$RecordEntry {
  @override
  final GiftRecord record;
  @override
  final Person person;
  @override
  final RecordType type;

  const RecordEntry({
    required this.record,
    required this.person,
    required this.type,
  });

  /// 이름을 비운 돈 기록은 유형 이름으로 보인다.
  String get displayTitle => record.title ?? type.name;
}
