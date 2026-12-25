import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/note/entity/note_draft.dart';
import 'package:walk/domain/gift/note/entity/note_kind.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';

import '../../../../support/gift_fakes.dart';

void main() {
  late TestApp app;
  late String minsu;
  setUp(() async {
    app = TestApp();
    minsu = okOf(await app.people.save(const PersonDraft(name: '민수'))).id;
  });
  tearDown(() => app.close());

  NoteDraft draft(String body, {String? id, NoteKind kind = NoteKind.like}) =>
      NoteDraft(id: id, personId: minsu, kind: kind, body: body);

  for (final (label, body, ok) in [
    ('빈칸', '  ', false),
    ('200자', '가' * 200, true),
    ('201자', '가' * 201, false),
  ]) {
    test('$label → ${ok ? '저장' : '거부'}', () async {
      final result = await app.notes.save(draft(body));
      ok
          ? expect(okOf(result).body, body)
          : expect(codeOf(result), FailureCode.noteBodyLength);
    });
  }

  test('앞뒤 공백을 빼고 저장한다', () async {
    okOf(await app.notes.save(draft(' 산미 있는 원두 ')));
    expect(okOf(await app.notes.getAll()).single.body, '산미 있는 원두');
  });

  test('고치면 글과 종류만 바뀐다', () async {
    final before = okOf(await app.notes.save(draft('향수')));
    app.clock.value = app.clock.value.add(const Duration(days: 1));
    okOf(
      await app.notes.save(
        draft('향 센 것', id: before.id, kind: NoteKind.dislike),
      ),
    );
    final after = okOf(await app.notes.getAll()).single;
    expect(after.id, before.id);
    expect(after.body, '향 센 것');
    expect(after.kind, NoteKind.dislike);
    expect(after.createdAt, before.createdAt);
    expect(after.updatedAt, app.clock.value);
  });

  test('없는 메모 · 없는 사람은 targetNotFound', () async {
    expect(
      codeOf(await app.notes.save(draft('컵', id: 'gone'))),
      FailureCode.targetNotFound,
    );
    okOf(await app.people.delete(minsu));
    expect(
      codeOf(await app.notes.save(draft('컵'))),
      FailureCode.targetNotFound,
    );
  });

  test('그 사람 것만 나중에 적은 것부터 흐르고, 지우면 빠진다', () async {
    final other = okOf(await app.people.save(const PersonDraft(name: '영희')));
    okOf(
      await app.notes.save(
        NoteDraft(personId: other.id, kind: NoteKind.like, body: '남의 것'),
      ),
    );
    final first = okOf(await app.notes.save(draft('먼저')));
    app.clock.value = app.clock.value.add(const Duration(minutes: 1));
    okOf(await app.notes.save(draft('나중')));

    Future<List<String>> bodies() async => [
      for (final n in okOf(await app.notes.watch(minsu).first)) n.body,
    ];
    expect(await bodies(), ['나중', '먼저']);
    okOf(await app.notes.delete(first.id));
    expect(await bodies(), ['나중']);
  });
}
