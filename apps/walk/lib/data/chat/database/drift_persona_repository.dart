import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/chat/persona/persona_repository.dart';
import '../../../domain/chat/persona/persona_trait.dart';
import 'chat_database.dart';

@LazySingleton(as: PersonaRepository)
class DriftPersonaRepository implements PersonaRepository {
  DriftPersonaRepository(this._db);

  final ChatDatabase _db;

  SimpleSelectStatement<$PersonaTraitsTable, PersonaTraitRow> _ordered() =>
      _db.select(_db.personaTraits)..orderBy([
        (p) => OrderingTerm.desc(p.strength),
        (p) => OrderingTerm.desc(p.lastSeenAt),
        (p) => OrderingTerm.desc(p.id),
      ]);

  @override
  Stream<List<PersonaTrait>> watchAll() =>
      _ordered().watch().map((rows) => rows.map(_from).toList());

  @override
  Future<List<PersonaTrait>> all() async =>
      (await _ordered().get()).map(_from).toList();

  @override
  Future<PersonaTrait> add(
    PersonaTraitDraft draft, {
    required DateTime now,
    int strength = minPersonaStrength,
  }) async {
    final text = normalizePersonaText(draft.text);
    if (text.isEmpty) throw ArgumentError.value(draft.text, 'text');
    final row = await _db
        .into(_db.personaTraits)
        .insertReturning(
          PersonaTraitsCompanion.insert(
            category: draft.category,
            body: text,
            strength: strength.clamp(minPersonaStrength, maxPersonaStrength),
            evidenceCount: const Value(1),
            createdAt: now,
            lastSeenAt: now,
          ),
        );
    return _from(row);
  }

  @override
  Future<void> update(PersonaTrait trait) =>
      (_db.update(
        _db.personaTraits,
      )..where((p) => p.id.equals(trait.id))).write(
        PersonaTraitsCompanion(
          category: Value(trait.category),
          body: Value(normalizePersonaText(trait.text)),
          strength: Value(trait.strength),
          evidenceCount: Value(trait.evidenceCount),
          lastSeenAt: Value(trait.lastSeenAt),
        ),
      );

  @override
  Future<void> restore(PersonaTrait trait) => _db
      .into(_db.personaTraits)
      .insertOnConflictUpdate(
        PersonaTraitsCompanion.insert(
          id: Value(trait.id),
          category: trait.category,
          body: trait.text,
          strength: trait.strength,
          evidenceCount: Value(trait.evidenceCount),
          createdAt: trait.createdAt,
          lastSeenAt: trait.lastSeenAt,
        ),
      );

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.personaTraits)..where((p) => p.id.equals(id))).go();

  @override
  Future<void> deleteAll() => _db.delete(_db.personaTraits).go();

  static PersonaTrait _from(PersonaTraitRow r) => PersonaTrait(
    id: r.id,
    category: r.category,
    text: r.body,
    strength: r.strength,
    evidenceCount: r.evidenceCount,
    createdAt: r.createdAt,
    lastSeenAt: r.lastSeenAt,
  );
}
