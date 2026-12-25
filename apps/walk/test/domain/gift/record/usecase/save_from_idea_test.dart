import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/note/entity/note.dart';
import 'package:walk/domain/gift/note/entity/note_draft.dart';
import 'package:walk/domain/gift/note/entity/note_kind.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/record/entity/builtin_record_types.dart';
import 'package:walk/domain/gift/record/entity/record_draft.dart';

import '../../../../support/gift_fakes.dart';

void main() {
  late TestApp app;
  late String minsu;
  setUp(() async {
    app = TestApp();
    minsu = okOf(await app.people.save(const PersonDraft(name: '민수'))).id;
  });
  tearDown(() => app.close());

  Future<Note> note([NoteKind kind = NoteKind.idea]) async => okOf(
    await app.notes.save(
      NoteDraft(personId: minsu, kind: kind, body: '핸드드립 세트'),
    ),
  );

  RecordDraft draft({String? personId, String title = '핸드드립 세트'}) =>
      RecordDraft(
        personId: personId ?? minsu,
        typeId: BuiltinRecordTypes.gift,
        title: title,
        occurredOn: CalendarDate(2026, 12, 25),
      );

  Future<int> recordCount() async =>
      okOf(await app.records.getEntries()).length;
  Future<String?> linkOf(Note n) async =>
      okOf(await app.notes.get(n.id))!.recordId;

  test('기록을 만들고 아이디어를 잇는다', () async {
    final idea = await note();
    final record = okOf(await app.records.saveFromIdea(idea.id, draft()));
    expect(await linkOf(idea), record.id);
    expect(await recordCount(), 1);
  });

  test('"선물"을 숨겼어도 된다', () async {
    final idea = await note();
    okOf(
      await app.records.setTypeHidden(BuiltinRecordTypes.gift, hidden: true),
    );
    okOf(await app.records.saveFromIdea(idea.id, draft()));
    expect(await recordCount(), 1);
  });

  test('이미 이은 아이디어면 기록도 남지 않는다', () async {
    final idea = await note();
    final first = okOf(await app.records.saveFromIdea(idea.id, draft()));
    expect(
      codeOf(await app.records.saveFromIdea(idea.id, draft())),
      FailureCode.targetNotFound,
    );
    expect(await recordCount(), 1);
    expect(await linkOf(idea), first.id);
  });

  test('아이디어가 아니거나, 다른 사람이거나, 없는 메모면 기록도 남지 않는다', () async {
    final other = okOf(await app.people.save(const PersonDraft(name: '영희')));
    final idea = await note();
    final like = await note(NoteKind.like);
    for (final result in [
      await app.records.saveFromIdea(like.id, draft()),
      await app.records.saveFromIdea(idea.id, draft(personId: other.id)),
      await app.records.saveFromIdea('gone', draft()),
    ]) {
      expect(codeOf(result), FailureCode.targetNotFound);
    }
    expect(await recordCount(), 0);
    expect(await linkOf(idea), isNull);
  });

  test('이름이 비면 잇지 않는다', () async {
    final idea = await note();
    expect(
      codeOf(await app.records.saveFromIdea(idea.id, draft(title: ' '))),
      FailureCode.recordTitleLength,
    );
    expect(await linkOf(idea), isNull);
  });

  test('이은 아이디어를 고쳐도 연결이 남는다', () async {
    final idea = await note();
    final record = okOf(await app.records.saveFromIdea(idea.id, draft()));
    okOf(
      await app.notes.save(
        NoteDraft(
          id: idea.id,
          personId: minsu,
          kind: NoteKind.idea,
          body: '드리퍼',
        ),
      ),
    );
    expect(await linkOf(idea), record.id);
  });

  test('기록을 지우면 지켜보던 목록에 아이디어가 돌아온다', () async {
    final idea = await note();
    final record = okOf(await app.records.saveFromIdea(idea.id, draft()));
    final links = <String?>[];
    final sub = app.notes
        .watch(minsu)
        .listen((r) => links.add(okOf(r).single.recordId));
    await pumpEventQueue();
    okOf(await app.records.delete(record.id));
    await pumpEventQueue();
    await sub.cancel();
    expect(links, [record.id, null]);
  });
}
