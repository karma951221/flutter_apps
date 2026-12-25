import 'package:freezed_annotation/freezed_annotation.dart';

import 'relation.dart';

part 'person.freezed.dart';

@freezed
class Person with _$Person {
  @override
  final String id;
  @override
  final String name;

  /// 맞춘 번호([normalizePhone]). 없으면 null 이고 빈 글은 쓰지 않는다.
  @override
  final String? phone;
  @override
  final Relation relation;
  @override
  final String? memo;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  const Person({
    required this.id,
    required this.name,
    this.phone,
    required this.relation,
    this.memo,
    required this.createdAt,
    required this.updatedAt,
  });
}
