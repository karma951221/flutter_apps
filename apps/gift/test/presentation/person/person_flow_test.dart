import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift/core/router/app_router.dart';
import 'package:gift/domain/common/calendar_date.dart';
import 'package:gift/domain/person/entity/device_contact.dart';
import 'package:gift/domain/person/entity/person_draft.dart';
import 'package:gift/domain/person/entity/relation.dart';
import 'package:gift/domain/record/entity/builtin_record_types.dart';
import 'package:gift/domain/record/entity/record_draft.dart';
import 'package:permission/permission.dart';

import '../../support/fakes.dart';
import '../../support/pump_gift.dart';

void main() {
  Future<void> seedMinsu(TestApp app) async {
    final minsu = okOf(
      await app.people.save(
        const PersonDraft(
          name: '민수',
          phone: '010-1234-5678',
          relation: Relation.friend,
        ),
      ),
    );
    okOf(
      await app.records.save(
        RecordDraft(
          personId: minsu.id,
          typeId: BuiltinRecordTypes.congratulation,
          amount: 100000,
          occurredOn: CalendarDate(2026, 5, 2),
        ),
      ),
    );
    okOf(await app.people.save(const PersonDraft(name: '이모')));
  }

  testWidgets('직접 등록하면 목록에 보인다', (tester) async {
    await pumpGift(tester, location: GiftPaths.people);
    expect(find.text('아직 등록한 사람이 없어요'), findsOneWidget);

    await tapText(tester, '직접 등록하기');
    await tester.enterText(field('이름'), '민수');
    await tester.enterText(field('전화번호 (선택)'), '010-1234-5678');
    await tapText(tester, '친구');
    await tapText(tester, '저장');

    expect(find.text('사람 등록'), findsNothing);
    expect(find.text('민수'), findsOneWidget);
  });

  testWidgets('겹친 번호는 그 사람으로 안내한다', (tester) async {
    await pumpGift(tester, location: GiftPaths.newPerson, seed: seedMinsu);
    await tester.enterText(field('이름'), '김민수');
    await tester.enterText(field('전화번호 (선택)'), '+82 10 1234 5678');
    await tapText(tester, '저장');

    expect(find.text('이미 등록된 번호예요 · 민수'), findsOneWidget);
    await tapText(tester, '민수 보기');
    expect(find.text('친구 · 010-1234-5678'), findsOneWidget);
  });

  testWidgets('이름 · 관계로 찾는다', (tester) async {
    await pumpGift(tester, location: GiftPaths.people, seed: seedMinsu);
    await tester.enterText(field('이름 · 번호로 찾기'), '1234');
    await tester.pumpAndSettle();
    expect(find.text('민수'), findsOneWidget);
    expect(find.text('이모'), findsNothing);

    await tapText(tester, '가족');
    expect(find.text('맞는 사람이 없어요'), findsOneWidget);
  });

  testWidgets('지우기 전에 함께 지워질 기록 수를 알린다', (tester) async {
    final app = await pumpGift(
      tester,
      location: GiftPaths.people,
      seed: seedMinsu,
    );
    await tapText(tester, '민수');
    expect(find.text('100,000원'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tapText(tester, '지우기');
    expect(find.textContaining('기록 1개도 함께'), findsOneWidget);
    await tapText(tester, '지우기');

    expect(find.text('민수'), findsNothing);
    expect(okOf(await app.records.getEntries()), isEmpty);
  });

  group('연락처 가져오기', () {
    Future<void> seedContacts(TestApp app) async {
      await seedMinsu(app);
      DeviceContact contact(String name, String? phone) => DeviceContact(
        id: name,
        name: name,
        phones: [if (phone != null) (raw: phone, isMobileLabel: true)],
      );
      app.contacts.result = Ok([
        contact('김민수', '+82 10-1234-5678'),
        contact('영희', '010-1111-2222'),
        contact('엄마', '010-3333-4444'),
        contact('어머니', '010-3333-4444'),
      ]);
    }

    testWidgets('등록된 사람은 고를 수 없고, 겹친 번호는 건너뛰었다고 알린다', (tester) async {
      final app = await pumpGift(
        tester,
        location: GiftPaths.people,
        seed: seedContacts,
      );
      await tester.tap(find.byTooltip('전화번호부에서 가져오기'));
      await tester.pumpAndSettle();
      expect(find.text('등록됨'), findsOneWidget);

      await tapText(tester, '김민수');
      expect(find.text('가져올 사람을 골라 주세요'), findsOneWidget);
      await tapText(tester, '영희');
      await tapText(tester, '엄마');
      await tapText(tester, '어머니');
      await tapText(tester, '3명 가져오기');

      expect(find.textContaining('2명을 가져왔어요'), findsOneWidget);
      expect(find.textContaining('1명은 이미 있거나'), findsOneWidget);
      expect(okOf(await app.personRepository.getAll()), hasLength(4));
      expect(find.text('어머니'), findsNothing);
    });

    testWidgets('찾다가도 고른 사람은 남는다', (tester) async {
      await pumpGift(
        tester,
        location: GiftPaths.importContacts,
        seed: seedContacts,
      );
      await tapText(tester, '영희');
      await tester.enterText(field('이름 · 번호로 찾기'), '엄마');
      await tester.pumpAndSettle();
      expect(find.text('영희'), findsNothing);
      expect(find.text('1명 가져오기'), findsOneWidget);
    });

    testWidgets('거부하면 다시 묻고, 직접 등록할 수 있다', (tester) async {
      final permission = FakePermissionSource(PermissionStatus.denied);
      await pumpGift(
        tester,
        location: GiftPaths.importContacts,
        seed: seedContacts,
        permission: permission,
      );
      expect(permission.requests, 1);
      expect(find.text('직접 등록하기'), findsOneWidget);

      permission.status = PermissionStatus.granted;
      await tapText(tester, '다시 허용하기');
      expect(permission.requests, 2);
      expect(find.text('영희'), findsOneWidget);
    });

    testWidgets('영구 거부면 설정으로 보내고, 돌아오면 다시 확인한다', (tester) async {
      final permission = FakePermissionSource(
        PermissionStatus.permanentlyDenied,
      );
      await pumpGift(
        tester,
        location: GiftPaths.importContacts,
        seed: seedContacts,
        permission: permission,
      );
      await tapText(tester, '설정에서 허용하기');
      expect(permission.openedSettings, 1);

      permission.status = PermissionStatus.granted;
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
      await tester.pumpAndSettle();
      expect(permission.requests, 1, reason: '돌아왔을 때는 묻지 않는다');
      expect(find.text('영희'), findsOneWidget);
    });

    testWidgets('읽지 못하면 다시 시도할 수 있다', (tester) async {
      final app = await pumpGift(
        tester,
        location: GiftPaths.importContacts,
        seed: (app) async => app.contacts.result = const Err(
          Failure.unknown(failureCode: FailureCode.contactsLoadFailed),
        ),
      );
      expect(find.text('연락처를 읽지 못했어요'), findsOneWidget);
      app.contacts.result = const Ok([]);
      await tapText(tester, '다시 시도');
      expect(find.text('전화번호부가 비어 있어요'), findsOneWidget);
    });
  });
}
