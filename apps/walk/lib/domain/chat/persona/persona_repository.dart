import 'persona_trait.dart';

/// "AI가 아는 나" 항목 저장소. chat DB 의 persona_traits.
abstract interface class PersonaRepository {
  /// 강도 높은 순 → 마지막 확인 최근 순. 바뀔 때마다 다시 낸다.
  Stream<List<PersonaTrait>> watchAll();

  Future<List<PersonaTrait>> all();

  /// 새 항목. 강도 [strength](기본 [minPersonaStrength]) · 근거 1. 만든 항목을 돌려준다.
  Future<PersonaTrait> add(
    PersonaTraitDraft draft, {
    required DateTime now,
    int strength = minPersonaStrength,
  });

  /// 글 · 분류 · 강도 · 근거 수 · 마지막 확인을 [trait] 값으로. 없으면 아무것도 안 한다.
  Future<void> update(PersonaTrait trait);

  /// 지운 항목을 그대로(같은 id) 되살린다 — 되돌리기.
  Future<void> restore(PersonaTrait trait);

  Future<void> delete(int id);

  Future<void> deleteAll();
}
