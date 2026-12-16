import 'package:flutter_test/flutter_test.dart';

import '../../support/diary_fixtures.dart';

void main() {
  late DiaryHarness h;

  setUp(() => h = DiaryHarness(now: DateTime(2026, 12, 1, 9)));
  tearDown(() => h.close());

  Future<String> create(String body) async => okValue(
    await h.repository.createEntry(
      entryDraft(body: body, occurredAt: DateTime(2026, 11, 1)),
    ),
  ).id;

  group('entriesChangedSince', () {
    test('since 뒤에 쓰거나 고친 기록을 updatedAt 오름차순으로 준다', () async {
      await create('옛 글');
      h.clock.value = DateTime(2026, 12, 2, 9);
      final b = await create('b');
      h.clock.value = DateTime(2026, 12, 3, 9);
      await create('c');
      h.clock.value = DateTime(2026, 12, 4, 9);
      okValue(
        await h.repository.updateEntry(
          b,
          entryDraft(body: 'b 고침', occurredAt: DateTime(2026, 11, 1)),
        ),
      );

      final result = await h.repository.entriesChangedSince(
        DateTime(2026, 12, 1, 12),
        limit: 10,
      );

      expect([for (final e in result) e.body], ['c', 'b 고침']);
    });

    test('since 와 같은 때는 빼고, 휴지통은 빼고, limit 만큼만', () async {
      await create('경계');
      h.clock.value = DateTime(2026, 12, 2, 9);
      final trashed = await create('버림');
      await h.trashDirectly(trashed);
      await create('하나');
      await create('둘');

      final result = await h.repository.entriesChangedSince(
        DateTime(2026, 12, 1, 9),
        limit: 1,
      );

      expect([for (final e in result) e.body], ['하나']);
    });
  });
}
