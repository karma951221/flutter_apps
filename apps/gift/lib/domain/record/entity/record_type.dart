import 'package:freezed_annotation/freezed_annotation.dart';

part 'record_type.freezed.dart';

@freezed
class RecordType with _$RecordType {
  @override
  final String id;
  @override
  final String name;

  /// 돈이면 금액이, 물건이면 이름이 필수다. 만든 뒤 바꾸지 않는다.
  @override
  final bool isCash;
  @override
  final bool isBuiltin;
  @override
  final int sortOrder;
  @override
  final DateTime? hiddenAt;

  const RecordType({
    required this.id,
    required this.name,
    required this.isCash,
    this.isBuiltin = false,
    required this.sortOrder,
    this.hiddenAt,
  });

  bool get isHidden => hiddenAt != null;
}
