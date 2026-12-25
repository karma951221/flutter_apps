import '../../common/text.dart';
import '../entity/contact_candidate.dart';
import '../entity/device_contact.dart';
import '../entity/person.dart';
import 'person_validator.dart';
import 'phone_number.dart';

/// 연락처를 가져오기 목록으로 바꾼다. 이름이 없는 연락처는 뺀다.
///
/// 번호 가운데 하나라도 등록돼 있으면 등록된 사람이다. 번호가 없으면 번호 없이 등록된
/// 같은 이름을 같은 사람으로 본다.
List<ContactCandidate> matchContacts(
  List<DeviceContact> contacts,
  List<Person> people,
) {
  final phones = {for (final p in people) ?p.phone: p.id};
  final phoneless = <String, List<String>>{};
  for (final p in people) {
    if (p.phone == null) (phoneless[p.name] ??= []).add(p.id);
  }
  final candidates = <ContactCandidate>[];
  for (final contact in contacts) {
    final name = blankToNull(contact.name);
    if (name == null) continue;
    final shortName = truncateText(name, PersonLimits.name).trim();
    final numbers = [
      for (final phone in contact.phones)
        if (normalizePhone(phone.raw) case final value?)
          (value: value, isMobileLabel: phone.isMobileLabel),
    ];
    final picked = _pick(numbers);
    final sameName = phoneless[shortName] ?? const [];
    // 고르면 저장되는 번호의 주인이 먼저다 — 저장 규칙이 그 번호로 사람을 찾는다.
    final registered = picked == null
        ? sameName.firstOrNull
        : phones[picked] ??
              numbers.map((n) => phones[n.value]).nonNulls.firstOrNull;
    candidates.add(
      ContactCandidate(
        contactId: contact.id,
        name: shortName,
        phone: picked,
        registeredPersonId: registered,
        sameNamePersonId:
            picked != null && registered == null && sameName.length == 1
            ? sameName.single
            : null,
      ),
    );
  }
  return candidates..sort((a, b) => a.name.compareTo(b.name));
}

String? _pick(List<({String value, bool isMobileLabel})> numbers) {
  if (numbers.isEmpty) return null;
  for (final n in numbers) {
    if (isMobile(n.value)) return n.value;
  }
  for (final n in numbers) {
    if (n.isMobileLabel) return n.value;
  }
  return numbers.first.value;
}
