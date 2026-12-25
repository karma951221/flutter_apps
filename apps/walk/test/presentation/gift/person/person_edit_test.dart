import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/presentation/gift/person/page/person_compare_page.dart';
import 'package:walk/presentation/gift/person/page/person_edit_page.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/ledger_seed.dart';
import '../../../support/pump_gift.dart';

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
