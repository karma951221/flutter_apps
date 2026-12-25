import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/person/entity/person.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/person/repository/person_repository.dart';
import 'package:walk/domain/gift/person/usecase/person_use_case.dart';
import 'package:walk/presentation/gift/person/page/person_compare_page.dart';
import 'package:walk/presentation/gift/person/page/person_edit_page.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/ledger_seed.dart';
import '../../../support/pump_gift.dart';

/// 쓰기가 [written] 까지 끝나지 않는 저장소.
class _SlowPeople implements PersonRepository {
  _SlowPeople(this.person);

  final Person person;
  final written = Completer<void>();

  @override
  Future<Result<Person?>> findById(String id) async => Ok(person);

  @override
  Future<Result<Person?>> findByPhone(String phone) async => const Ok(null);

  @override
  Future<Result<void>> update(Person person) async {
    await written.future;
    return const Ok(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  /// 번호 있는 민수와 지연을 두고 지연을 고친다.
  Future<TestApp> openJiyeon(WidgetTester tester) {
    late String id;
    return pumpGift(
      tester,
      seed: (app) async {
        okOf(
          await app.people.save(
            const PersonDraft(name: '민수', phone: '010-1234-5678'),
          ),
        );
        id = okOf(
          await app.people.save(
            const PersonDraft(name: '지연', phone: '010-9999-8888'),
          ),
        ).id;
      },
      open: (context) => PersonEditPage.open(context, personId: id),
    );
  }

  testWidgets('이름과 번호만 있고, 고치면 저장된다', (tester) async {
    final app = await openJiyeon(tester);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.widgetWithText(TextField, '010-9999-8888'), findsOneWidget);

    await tester.enterText(field('이름'), '김지연');
    await tester.enterText(field('전화번호 (선택)'), '');
    await tapText(tester, '저장');
    expect(find.byType(PersonEditPage), findsNothing);
    expect((await app.personNamed('김지연')).phone, isNull);
  });

  testWidgets('겹친 번호는 저장하지 않고 그 사람의 비교 화면으로 안내한다', (tester) async {
    final app = await openJiyeon(tester);
    await tester.enterText(field('전화번호 (선택)'), '+82 10 1234 5678');
    await tapText(tester, '저장');

    expect(find.text('이미 등록된 번호예요 · 민수'), findsOneWidget);
    expect((await app.personNamed('지연')).phone, '01099998888');
    await tapText(tester, '민수 보기');
    final compare = tester.widget<PersonComparePage>(
      find.byType(PersonComparePage),
    );
    expect(compare.personId, (await app.personNamed('민수')).id);
  });

  testWidgets('고친 채 닫으면 버리기를 확인하고, 되돌려 놓았으면 바로 닫힌다', (tester) async {
    final app = await openJiyeon(tester);
    for (final (label, edited, original) in [
      ('이름', '김지연', '지연'),
      ('전화번호 (선택)', '', '010-9999-8888'),
    ]) {
      await tester.enterText(field(label), edited);
      await tester.pumpAndSettle();
      await goBack(tester);
      expect(find.text('적던 것을 버릴까요?'), findsOneWidget, reason: label);
      await tapText(tester, '취소');
      expect(find.byType(PersonEditPage), findsOneWidget);
      await tester.enterText(field(label), original);
      await tester.pumpAndSettle();
    }
    await goBack(tester);
    expect(find.byType(PersonEditPage), findsNothing);

    expect((await app.personNamed('지연')).phone, '01099998888');
  });

  testWidgets('저장하는 동안에는 뒤로 가도 닫히지 않는다', (tester) async {
    late _SlowPeople people;
    await pumpGift(
      tester,
      seed: (app) async => people = _SlowPeople(
        okOf(await app.people.save(const PersonDraft(name: '지연'))),
      ),
      open: (context) {
        getIt
          ..unregister<PersonUseCase>()
          ..registerSingleton<PersonUseCase>(
            PersonUseCase(
              people,
              FakeContactSource(),
              SequentialIds(),
              getIt<Clock>(),
            ),
          );
        return PersonEditPage.open(context, personId: people.person.id);
      },
    );
    await tester.enterText(field('이름'), '김지연');
    await tester.tap(find.text('저장'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    // 진행 표시가 돌고 있어 끝날 때까지 기다릴 수 없다. 닫히는 전환만큼만 보낸다.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PersonEditPage), findsOneWidget);
    expect(find.text('적던 것을 버릴까요?'), findsNothing);

    people.written.complete();
    await tester.pumpAndSettle();
    expect(find.byType(PersonEditPage), findsNothing);
  });

  testWidgets('번호를 다시 고치면 안내가 사라진다', (tester) async {
    await openJiyeon(tester);
    await tester.enterText(field('전화번호 (선택)'), '010-1234-5678');
    await tapText(tester, '저장');
    expect(find.text('민수 보기'), findsOneWidget);
    await tester.enterText(field('전화번호 (선택)'), '010-1234-56');
    await tester.pumpAndSettle();
    expect(find.text('민수 보기'), findsNothing);
  });
}
