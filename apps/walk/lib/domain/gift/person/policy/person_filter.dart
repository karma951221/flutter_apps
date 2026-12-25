import '../entity/person.dart';
import '../entity/relation.dart';

/// 이름(대소문자 무시) 또는 번호의 일부로 찾는다.
List<Person> filterPeople(
  List<Person> people, {
  String query = '',
  Relation? relation,
}) => [
  for (final person in people)
    if ((relation == null || person.relation == relation) &&
        matchesPersonQuery(person.name, person.phone, query))
      person,
];

bool matchesPersonQuery(String name, String? phone, String query) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty || name.toLowerCase().contains(text)) return true;
  // 숫자와 하이픈만 적었을 때만 번호로 찾는다 — "김1" 이 모든 번호에 걸리지 않게.
  if (phone == null || !RegExp(r'^[\d\s+-]+$').hasMatch(text)) return false;
  final digits = text.replaceAll(RegExp(r'\D'), '');
  return digits.isNotEmpty && phone.contains(digits);
}
