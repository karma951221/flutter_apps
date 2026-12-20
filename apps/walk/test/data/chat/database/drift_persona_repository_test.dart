import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/chat/database/chat_database.dart';
import 'package:walk/data/chat/database/drift_persona_repository.dart';
import 'package:walk/domain/chat/persona/persona_trait.dart';

void main() {
  final t0 = DateTime(2026, 12, 1, 9);
  late ChatDatabase db;
  late DriftPersonaRepository repo;

  setUp(() {
    db = ChatDatabase(NativeDatabase.memory());
    repo = DriftPersonaRepository(db);
  });
  tearDown(() => db.close());

  test('add 는 강도 1 · 근거 1, 글을 정리한다', () async {
    final t = await repo.add((
      category: PersonaCategory.taste,
      text: '  국물\n요리 ',
    ), now: t0);
    expect(t.text, '국물 요리');
    expect(t.strength, 1);
    expect(t.evidenceCount, 1);
    expect(t.createdAt, t0);
    expect(await repo.all(), [t]);
  });

  test('빈 글은 만들지 않는다', () async {
    expect(
      () => repo.add((category: PersonaCategory.style, text: ' '), now: t0),
      throwsArgumentError,
    );
  });

  test('강도 높은 순 → 마지막 확인 최근 순', () async {
    final a = await repo.add((
      category: PersonaCategory.style,
      text: 'a',
    ), now: t0);
    final b = await repo.add((
      category: PersonaCategory.style,
      text: 'b',
    ), now: t0);
    final c = await repo.add((
      category: PersonaCategory.style,
      text: 'c',
    ), now: t0);
    await repo.update(a.copyWith(strength: 3));
    await repo.update(c.copyWith(lastSeenAt: t0.add(const Duration(days: 1))));
    expect((await repo.all()).map((t) => t.text), ['a', 'c', 'b']);
    expect(b.id, isNot(a.id));
  });

  test('update · delete · restore(같은 id) · deleteAll', () async {
    final a = await repo.add((
      category: PersonaCategory.style,
      text: 'a',
    ), now: t0);
    final changed = a.copyWith(
      text: 'a2',
      category: PersonaCategory.avoid,
      strength: 4,
      evidenceCount: 5,
    );
    await repo.update(changed);
    expect(await repo.all(), [changed]);

    await repo.delete(a.id);
    expect(await repo.all(), isEmpty);
    await repo.restore(changed);
    expect(await repo.all(), [changed]);

    await repo.deleteAll();
    expect(await repo.all(), isEmpty);
  });

  test('watchAll 은 바뀔 때마다 다시 낸다', () async {
    final seen = <int>[];
    final sub = repo.watchAll().listen((l) => seen.add(l.length));
    await pumpEventQueue();
    await repo.add((category: PersonaCategory.style, text: 'a'), now: t0);
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, [0, 1]);
  });
}
