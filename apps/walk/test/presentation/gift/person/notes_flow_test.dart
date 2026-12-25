import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/note/entity/note.dart';
import 'package:walk/domain/gift/note/entity/note_draft.dart';
import 'package:walk/domain/gift/note/entity/note_kind.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/record/entity/builtin_record_types.dart';
import 'package:walk/domain/gift/record/entity/direction.dart';
import 'package:walk/presentation/gift/common/widget/list_loading.dart';
import 'package:walk/presentation/gift/person/page/person_detail_page.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/pump_gift.dart';

/// 사람 상세의 아이디어 · 취향, 그리고 "선물했어요".
void main() {
  const idea = '무선 이어폰';

  Future<void> seedMinsu(TestApp app) async =>
      okOf(await app.people.save(const PersonDraft(name: '민수')));

  Future<Note> addNote(TestApp app, NoteKind kind, String body) async {
    final person = okOf(await app.personRepository.getAll()).single;
    return okOf(
      await app.notes.save(
        NoteDraft(personId: person.id, kind: kind, body: body),
      ),
    );
  }

  Future<void> seedIdea(TestApp app) async {
    await seedMinsu(app);
    await addNote(app, NoteKind.idea, idea);
  }

  Future<TestApp> pumpDetail(
    WidgetTester tester,
    Future<void> Function(TestApp app) seed, {
    Size size = const Size(400, 860),
    Locale locale = const Locale('ko'),
  }) async {
    late String id;
    return pumpGift(
      tester,
      size: size,
      locale: locale,
      seed: (app) async {
        await seed(app);
        id = okOf(await app.personRepository.getAll()).single.id;
      },
      open: (context) => PersonDetailPage.open(context, id),
    );
  }

  Future<void> tapTip(WidgetTester tester, String tip) async {
    await tester.tap(find.byTooltip(tip));
    await tester.pumpAndSettle();
  }

  testWidgets('아이디어를 적고, 고치고, 지운다', (tester) async {
    final app = await pumpDetail(tester, seedMinsu);
    await tapTip(tester, '아이디어 추가');
    await tapText(tester, '저장');
    expect(find.text('메모를 1~200자로 적어 주세요'), findsOneWidget);

    await tester.enterText(field('한 줄 메모'), idea);
    await tapText(tester, '저장');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text(idea), findsOneWidget);

    await tapText(tester, idea);
    await tester.enterText(field('한 줄 메모'), '유선 이어폰');
    await tapText(tester, '저장');
    expect(find.text(idea), findsNothing);

    await tapText(tester, '유선 이어폰');
    await tapTip(tester, '지우기');
    await tapText(tester, '지우기');
    expect(find.text('유선 이어폰'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(okOf(await app.notes.getAll()), isEmpty);
  });

  testWidgets('취향은 종류를 골라 적고, 종류를 바꿀 수 있다', (tester) async {
    final app = await pumpDetail(tester, seedMinsu);
    await tapTip(tester, '취향 추가');
    await tapText(tester, '사이즈');
    await tester.enterText(field('한 줄 메모'), '산미 있는 원두');
    await tapText(tester, '저장');
    expect(find.text('산미 있는 원두'), findsOneWidget);
    expect(find.text('사이즈'), findsOneWidget);

    await tapText(tester, '산미 있는 원두');
    await tapText(tester, '좋아함');
    await tapText(tester, '저장');
    expect(find.text('사이즈'), findsNothing);
    expect(okOf(await app.notes.getAll()).single.kind, NoteKind.like);
    // 취향은 선물할 수 있는 것이 아니다.
    expect(find.text('선물했어요'), findsNothing);
  });

  testWidgets('선물했어요 — 채워진 기록을 저장하면 아이디어가 기록이 되고, 기록을 지우면 돌아온다', (
    tester,
  ) async {
    final app = await pumpDetail(tester, seedIdea);
    await tapText(tester, '선물했어요');

    expect(find.text('기록 적기'), findsOneWidget);
    expect(find.widgetWithText(TextField, idea), findsOneWidget);
    expect(find.text('사람은 바꿀 수 없어요'), findsOneWidget);
    expect(find.text('저장하고 계속 추가'), findsNothing);
    await tester.enterText(field('금액 (선택)'), '89000');
    await tapText(tester, '저장');

    expect(find.text('선물했어요'), findsNothing);
    expect(find.text(idea), findsOneWidget);
    expect(find.text('89,000원'), findsOneWidget);
    final record = okOf(await app.records.getEntries()).single.record;
    expect(record.typeId, BuiltinRecordTypes.gift);
    expect(record.direction, Direction.given);
    expect(okOf(await app.notes.getAll()).single.recordId, record.id);

    await tapText(tester, idea);
    await tapMenu(tester, '지우기');
    await tapText(tester, '지우기');
    expect(find.text('선물했어요'), findsOneWidget);
    expect(okOf(await app.records.getEntries()), isEmpty);
  });

  testWidgets('그냥 닫으면 아이디어가 그대로 남는다', (tester) async {
    final app = await pumpDetail(tester, seedIdea);
    await tapText(tester, '선물했어요');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('선물했어요'), findsOneWidget);
    expect(okOf(await app.records.getEntries()), isEmpty);
  });

  testWidgets('"선물" 유형을 숨겼어도 선물로 적는다', (tester) async {
    final app = await pumpDetail(tester, (app) async {
      await seedIdea(app);
      okOf(
        await app.records.setTypeHidden(BuiltinRecordTypes.gift, hidden: true),
      );
    });
    await tapText(tester, '선물했어요');
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '선물'),
    );
    expect(chip.selected, isTrue);
    await tapText(tester, '저장');
    expect(
      okOf(await app.records.getEntries()).single.type.id,
      BuiltinRecordTypes.gift,
    );
  });

  testWidgets('적는 사이에 아이디어가 지워졌으면 저장하지 못하고 까닭을 보인다', (tester) async {
    final app = await pumpDetail(tester, seedIdea);
    await tapText(tester, '선물했어요');
    final note = okOf(await app.notes.getAll()).single;
    okOf(await app.notes.delete(note.id));
    await tapText(tester, '저장');
    expect(find.byType(SnackBar), findsOneWidget);
    expect(okOf(await app.records.getEntries()), isEmpty);
  });

  testWidgets('360×640 · 글자 1.3배 · 영어에서 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpDetail(
      tester,
      (app) async {
        await seedIdea(app);
        await addNote(app, NoteKind.like, '산미 있는 원두 ' * 8);
        await addNote(app, NoteKind.idea, '아주 긴 아이디어 ' * 8);
      },
      size: const Size(360, 640),
      locale: const Locale('en'),
    );
    expect(tester.takeException(), isNull);
    await tapText(tester, 'I gave this');
    expect(tester.takeException(), isNull);
    // 저장은 스크롤 없이 보인다.
    expect(tester.getRect(find.text('Save')).bottom, lessThan(640));
  });

  testWidgets('목록 안에서도 로딩을 그릴 수 있다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: ListView(children: const [ListLoading()])),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
