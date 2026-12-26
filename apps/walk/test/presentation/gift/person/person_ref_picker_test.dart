import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission/permission.dart';
import 'package:walk/domain/gift/ledger/entity/person_ref.dart';
import 'package:walk/domain/gift/person/entity/device_contact.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/presentation/gift/person/widget/person_ref_picker.dart';

import '../../../support/gift_fakes.dart';
import '../../../support/pump_gift.dart';

/// 답이 늦는 권한 창. 답하기 전에 다시 눌리거나 앱으로 돌아온 것을 흉내 낸다.
class _SlowPermission extends FakePermissionSource {
  _SlowPermission() : super(PermissionStatus.denied);

  final answer = Completer<void>();

  @override
  Future<PermissionStatus> request() async {
    requests++;
    await answer.future;
    return status;
  }
}

void main() {
  PersonRef? picked;
  var closed = false;

  setUp(() {
    picked = null;
    closed = false;
  });

  DeviceContact contact(String name, [String? phone]) => DeviceContact(
    id: '$name$phone',
    name: name,
    phones: [if (phone != null) (raw: phone, isMobileLabel: true)],
  );

  Future<TestApp> openPicker(
    WidgetTester tester, {
    List<PersonDraft> people = const [],
    List<DeviceContact> contacts = const [],
    FakePermissionSource? permission,
    String? notice,
    Size size = const Size(400, 860),
  }) => pumpGift(
    tester,
    size: size,
    permission: permission,
    seed: (app) async {
      for (final draft in people) {
        okOf(await app.people.save(draft));
      }
      app.contacts.result = Ok(contacts);
    },
    open: (context) async {
      picked = await showPersonRefPicker(context, notice: notice);
      closed = true;
      return null;
    },
  );

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(field('이름 · 번호로 찾기'), query);
    await tester.pumpAndSettle();
  }

  void leaveAndReturn(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  const minsu = PersonDraft(name: '민수', phone: '010-1234-5678');

  testWidgets('주고받은 사람이 먼저고, 등록된 연락처는 되풀이하지 않는다', (tester) async {
    await openPicker(
      tester,
      people: [minsu],
      contacts: [contact('김민수', '010-1234-5678'), contact('가영', '010-1')],
    );

    expect(find.text('김민수'), findsNothing);
    expect(
      tester.getTopLeft(find.text('민수')).dy,
      lessThan(tester.getTopLeft(find.text('가영')).dy),
    );
    expect(find.text('주고받은 사람'), findsOneWidget);
    expect(find.text('전화번호부'), findsOneWidget);
  });

  testWidgets('연락처에 다른 이름으로 있어도 그 이름으로 찾는다', (tester) async {
    await openPicker(
      tester,
      people: [minsu],
      contacts: [contact('김대리', '010-1234-5678')],
    );
    await search(tester, '김대리');

    await tapText(tester, '민수');
    expect(picked, isA<ExistingPerson>());
  });

  testWidgets('주고받은 사람을 고른다', (tester) async {
    await openPicker(tester, people: [minsu]);
    await tapText(tester, '민수');

    expect(
      picked,
      isA<ExistingPerson>().having((r) => r.person.name, 'name', '민수'),
    );
  });

  testWidgets('권한은 [전화번호부에서 찾기]를 누를 때 처음 묻는다', (tester) async {
    final permission = FakePermissionSource(PermissionStatus.denied);
    await openPicker(
      tester,
      contacts: [contact('영희', '010-1111-2222')],
      permission: permission,
    );
    expect(permission.requests, 0);
    expect(find.text('영희'), findsNothing);

    permission.status = PermissionStatus.granted;
    await tapText(tester, '전화번호부에서 찾기');
    expect(permission.requests, 1);
    expect(find.text('영희'), findsOneWidget);
    expect(find.text('전화번호부에서 찾기'), findsNothing);
  });

  testWidgets('이미 허용했으면 바로 보인다', (tester) async {
    final permission = FakePermissionSource();
    await openPicker(
      tester,
      contacts: [contact('영희', '010-1111-2222')],
      permission: permission,
    );

    expect(find.text('영희'), findsOneWidget);
    expect(find.text('010-1111-2222'), findsOneWidget);
    expect(find.text('전화번호부에서 찾기'), findsNothing);
    expect(permission.requests, 0);
  });

  testWidgets('영구 거부면 설정으로 보내고, 이름은 더할 수 있다', (tester) async {
    final permission = FakePermissionSource(PermissionStatus.permanentlyDenied);
    await openPicker(tester, permission: permission);
    await tapText(tester, '설정에서 허용하기');
    expect(permission.openedSettings, 1);
    expect(permission.requests, 0);

    await search(tester, '민수');
    await tapText(tester, "'민수' 새로 추가");
    expect(picked, const PersonRef.named('민수'));
  });

  testWidgets('설정에서 허용하고 돌아오면 묻지 않고 보인다', (tester) async {
    final permission = FakePermissionSource(PermissionStatus.permanentlyDenied);
    await openPicker(
      tester,
      contacts: [contact('영희', '010-1111-2222')],
      permission: permission,
    );

    permission.status = PermissionStatus.granted;
    leaveAndReturn(tester);
    await tester.pumpAndSettle();

    expect(find.text('영희'), findsOneWidget);
    expect(permission.requests, 0);
  });

  testWidgets('권한을 묻는 사이 돌아와도 연락처는 한 번만 읽는다', (tester) async {
    final permission = _SlowPermission();
    final app = await openPicker(
      tester,
      contacts: [contact('영희', '010-1111-2222')],
      permission: permission,
    );
    await tester.tap(find.text('전화번호부에서 찾기'));
    await tester.pump();

    // 허용을 누르면 창이 닫히며 앱으로 돌아오고, 요청의 답은 그 뒤에 온다.
    permission.status = PermissionStatus.granted;
    leaveAndReturn(tester);
    await tester.pump();
    permission.answer.complete();
    await tester.pumpAndSettle();

    expect(find.text('영희'), findsOneWidget);
    expect(app.contacts.loads, 1);
  });

  testWidgets('[전화번호부에서 찾기]를 두 번 눌러도 한 번만 묻는다', (tester) async {
    final permission = _SlowPermission();
    await openPicker(tester, permission: permission);
    await tester.tap(find.text('전화번호부에서 찾기'));
    await tester.tap(find.text('전화번호부에서 찾기'));
    permission.answer.complete();
    await tester.pumpAndSettle();
    expect(permission.requests, 1);

    await tapText(tester, '전화번호부에서 찾기');
    expect(permission.requests, 2, reason: '거부한 뒤에는 다시 물을 수 있다');
  });

  testWidgets('연락처가 모두 등록돼 있으면 빈 머리를 두지 않는다', (tester) async {
    await openPicker(
      tester,
      people: [minsu],
      contacts: [contact('민수', '010-1234-5678')],
    );
    expect(find.text('전화번호부'), findsNothing);

    await search(tester, '없는 이름');
    expect(find.text('전화번호부'), findsOneWidget);
    expect(find.text('맞는 연락처가 없어요'), findsOneWidget);
  });

  testWidgets('찾은 연락처가 모두 위에 있는 사람이면 없다고 하지 않는다', (tester) async {
    await openPicker(
      tester,
      people: [minsu],
      contacts: [contact('김대리', '010-1234-5678'), contact('영희', '010-1')],
    );
    for (final query in ['김대리', '1234']) {
      await search(tester, query);
      expect(find.text('민수'), findsOneWidget);
      expect(find.text('맞는 연락처가 없어요'), findsNothing);
      expect(find.text('전화번호부'), findsNothing);
    }
  });

  testWidgets('권한을 거부하면 이름을 적어도 된다고 알린다', (tester) async {
    const hint = '허용하지 않아도 위에 이름을 적어 추가할 수 있어요.';
    final permission = FakePermissionSource(PermissionStatus.denied);
    await openPicker(
      tester,
      contacts: [contact('영희', '010-1111-2222')],
      permission: permission,
    );
    expect(find.text('고른 사람의 이름과 번호만 저장해요.'), findsOneWidget);
    expect(find.text(hint), findsNothing);

    await tapText(tester, '전화번호부에서 찾기');
    expect(find.text(hint), findsOneWidget);

    permission.status = PermissionStatus.granted;
    await tapText(tester, '전화번호부에서 찾기');
    expect(find.text('영희'), findsOneWidget);
    expect(find.text(hint), findsNothing);
  });

  testWidgets('연락처를 고르기만 해서는 저장하지 않는다', (tester) async {
    final app = await openPicker(
      tester,
      contacts: [contact('영희', '010-1111-2222')],
    );
    await tapText(tester, '영희');

    expect(picked, const PersonRef.contact(name: '영희', phone: '01011112222'));
    expect(okOf(await app.personRepository.getAll()), isEmpty);
  });

  group('이름만 있는 민수가 있는데 번호 있는 민수를 고르면', () {
    Future<void> pickContact(WidgetTester tester) async {
      await openPicker(
        tester,
        people: [const PersonDraft(name: '민수')],
        contacts: [contact('민수', '010-1234-5678')],
      );
      await tapText(tester, '010-1234-5678');
      expect(find.text('이미 있는 민수와 같은 사람인가요?'), findsOneWidget);
      expect(closed, isFalse);
    }

    testWidgets('같은 사람이면 번호를 채운다', (tester) async {
      await pickContact(tester);
      await tapText(tester, '같은 사람');

      expect(
        picked,
        isA<ContactPerson>().having((r) => r.fillPersonId, 'fill', isNotNull),
      );
    });

    testWidgets('다른 사람이면 새로 만든다', (tester) async {
      await pickContact(tester);
      await tapText(tester, '다른 사람');

      expect(picked, const PersonRef.contact(name: '민수', phone: '01012345678'));
    });

    testWidgets('바깥을 눌러 닫으면 시트에 남는다', (tester) async {
      await pickContact(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.text('이미 있는 민수와 같은 사람인가요?'), findsNothing);
      expect(find.text('누구와 주고받았나요?'), findsOneWidget);
      expect(closed, isFalse);
    });
  });

  testWidgets('받침이 있는 이름에는 "과"를 붙인다', (tester) async {
    await openPicker(
      tester,
      people: [const PersonDraft(name: '영준')],
      contacts: [contact('영준', '010-1234-5678')],
    );
    await tapText(tester, '010-1234-5678');

    expect(find.text('이미 있는 영준과 같은 사람인가요?'), findsOneWidget);
  });

  testWidgets('같은 이름이 있어도 끝에 새로 추가가 있다', (tester) async {
    await openPicker(
      tester,
      people: [minsu],
      contacts: [contact('민수네', '010-1111-2222')],
    );
    expect(find.textContaining('새로 추가'), findsNothing);
    await search(tester, ' 민수 ');

    expect(
      tester.getTopLeft(find.text("'민수' 새로 추가")).dy,
      greaterThan(tester.getTopLeft(find.text('민수네')).dy),
    );
    await tapText(tester, "'민수' 새로 추가");
    expect(picked, const PersonRef.named('민수'));
  });

  testWidgets('새 이름은 30자까지다', (tester) async {
    await openPicker(tester);
    await search(tester, '긴' * 40);
    await tapText(tester, "'${'긴' * 30}' 새로 추가");

    expect(picked, PersonRef.named('긴' * 30));
  });

  testWidgets('연락처를 읽지 못하면 시트 안에서 알리고 다시 시도한다', (tester) async {
    final app = await pumpGift(
      tester,
      seed: (app) async => app.contacts.result = const Err(
        Failure.unknown(failureCode: FailureCode.contactsLoadFailed),
      ),
      open: (context) => showPersonRefPicker(context),
    );
    expect(find.text('연락처를 읽지 못했어요'), findsOneWidget);

    app.contacts.result = Ok([contact('영희', '010-1111-2222')]);
    await tapText(tester, '다시 시도');
    expect(find.text('영희'), findsOneWidget);
  });

  testWidgets('알림은 제목 밑에 보인다', (tester) async {
    await openPicker(tester, notice: '지운 사람이에요');
    expect(find.text('지운 사람이에요'), findsOneWidget);
  });

  testWidgets('긴 전화번호부는 보이는 만큼만 그린다', (tester) async {
    await openPicker(
      tester,
      contacts: [
        for (var i = 0; i < 1500; i++)
          contact('사람${'$i'.padLeft(4, '0')}', '010-0000-${1000 + i}'),
      ],
      size: const Size(360, 640),
    );

    expect(find.text('사람0000'), findsOneWidget);
    expect(
      find.byType(ListTile, skipOffstage: false).evaluate().length,
      lessThan(30),
    );
  });
}
