import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/gift/common/calendar_date.dart';
import 'package:walk/domain/gift/person/entity/person_draft.dart';
import 'package:walk/domain/gift/record/entity/builtin_record_types.dart';
import 'package:walk/domain/gift/record/entity/direction.dart';
import 'package:walk/domain/gift/record/entity/record_draft.dart';
import 'package:walk/domain/gift/record/entity/record_type.dart';

import '../../../../support/gift_fakes.dart';

void main() {
  late TestApp app;
  late String minsu;
  setUp(() async {
    app = TestApp();
    minsu = okOf(await app.people.save(const PersonDraft(name: '민수'))).id;
  });
  tearDown(() => app.close());

  RecordDraft draft({
    String? id,
    String typeId = BuiltinRecordTypes.gift,
    String title = '',
    int? amount,
    CalendarDate? on,
  }) => RecordDraft(
    id: id,
    personId: minsu,
    typeId: typeId,
    title: title,
    amount: amount,
    occurredOn: on ?? CalendarDate(2026, 12, 25),
  );

  group('저장', () {
    const cash = BuiltinRecordTypes.congratulation;
    const gift = BuiltinRecordTypes.gift;
    final cases = <(String, String, int?, FailureCode?)>[
      (gift, '머그컵', null, null),
      (gift, '머그컵', 20000, null),
      (gift, ' ', 20000, FailureCode.recordTitleLength),
      (gift, '가' * 201, null, FailureCode.recordTitleLength),
      (cash, '', 100000, null),
      (cash, '결혼 축하', 100000, null),
      (cash, '결혼 축하', null, FailureCode.recordAmountRequired),
      (cash, '', 0, FailureCode.recordAmountRequired),
      (cash, '', -1, FailureCode.recordAmountRequired),
    ];
    for (final (type, title, amount, code) in cases) {
      final short = title.length > 10 ? '${title.length}자' : '"$title"';
      test('$type $short $amount → ${code?.name ?? '저장'}', () async {
        final result = await app.records.save(
          draft(typeId: type, title: title, amount: amount),
        );
        if (code == null) {
          okOf(result);
        } else {
          expect(codeOf(result), code);
        }
      });
    }

    test('물건의 0원은 비운 것이다', () async {
      final record = okOf(await app.records.save(draft(title: '컵', amount: 0)));
      expect(record.amount, isNull);
    });

    test('사람을 안 고르면 거부한다', () async {
      expect(
        codeOf(
          await app.records.save(draft(title: '컵').copyWith(personId: null)),
        ),
        FailureCode.recordPersonRequired,
      );
    });

    test('고쳐도 사람은 바뀌지 않는다', () async {
      final other = okOf(
        await app.people.save(const PersonDraft(name: '영희')),
      ).id;
      final record = okOf(await app.records.save(draft(title: '컵')));
      final edited = okOf(
        await app.records.save(
          draft(id: record.id, title: '큰 컵').copyWith(personId: other),
        ),
      );
      expect(edited.personId, minsu);
      expect(okOf(await app.records.get(record.id))?.title, '큰 컵');
    });

    test('숨긴 유형의 기록도 고칠 수 있다', () async {
      final record = okOf(await app.records.save(draft(title: '컵')));
      okOf(await app.records.setTypeHidden(gift, hidden: true));
      okOf(await app.records.save(draft(id: record.id, title: '큰 컵')));
    });

    test('지워진 사람에게는 저장되지 않는다', () async {
      okOf(await app.people.delete(minsu));
      expect(
        codeOf(await app.records.save(draft(title: '컵'))),
        FailureCode.targetNotFound,
      );
    });
  });

  test('늦은 날짜부터, 같은 날이면 나중에 적은 것부터. 조건으로 거른다', () async {
    Future<void> add(String title, CalendarDate on, [Direction? d]) async {
      app.clock.value = app.clock.value.add(const Duration(minutes: 1));
      okOf(
        await app.records.save(
          draft(title: title, on: on).copyWith(direction: d ?? Direction.given),
        ),
      );
    }

    await add('옛것', CalendarDate(2025, 1, 1));
    await add('먼저', CalendarDate(2026, 1, 1));
    await add('나중', CalendarDate(2026, 1, 1), Direction.received);

    final all = okOf(await app.records.watchEntries().first);
    expect(all.map((e) => e.displayTitle), ['나중', '먼저', '옛것']);
    expect(all.first.person.name, '민수');
    final received = await app.records
        .watchEntries(personId: minsu, direction: Direction.received)
        .first;
    expect(okOf(received).single.displayTitle, '나중');
    final cash = await app.records
        .watchEntries(typeId: BuiltinRecordTypes.allowance)
        .first;
    expect(okOf(cash), isEmpty);
  });

  test('이름을 비운 돈 기록은 유형 이름으로 보이고, 유형 이름을 바꾸면 따라간다', () async {
    final type = okOf(await app.records.addType('병문안', isCash: true));
    okOf(await app.records.save(draft(typeId: type.id, amount: 50000)));
    expect(okOf(await app.records.getEntries()).single.displayTitle, '병문안');
    okOf(await app.records.renameType(type.id, '문병'));
    expect(okOf(await app.records.getEntries()).single.displayTitle, '문병');
  });

  group('유형', () {
    Future<List<RecordType>> types() async =>
        okOf(await app.records.watchTypes().first);

    test('더하면 맨 뒤에 온다', () async {
      final added = okOf(await app.records.addType(' 돌반지 ', isCash: false));
      expect(added.name, '돌반지');
      expect((await types()).last, added);
    });

    test('이름은 1~12자이고 숨긴 유형과도 겹칠 수 없다', () async {
      okOf(
        await app.records.setTypeHidden(
          BuiltinRecordTypes.allowance,
          hidden: true,
        ),
      );
      expect(
        codeOf(await app.records.addType('용돈 ', isCash: true)),
        FailureCode.recordTypeNameTaken,
      );
      for (final name in [' ', '가' * 13]) {
        expect(
          codeOf(await app.records.addType(name, isCash: true)),
          FailureCode.recordTypeNameLength,
        );
      }
    });

    test('기본 유형은 이름을 바꾸거나 지울 수 없다', () async {
      expect(
        codeOf(await app.records.renameType(BuiltinRecordTypes.gift, '물건')),
        FailureCode.recordTypeBuiltin,
      );
      expect(
        codeOf(await app.records.deleteType(BuiltinRecordTypes.gift)),
        FailureCode.recordTypeBuiltin,
      );
    });

    test('제 이름 그대로 저장할 수 있다', () async {
      final type = okOf(await app.records.addType('돌반지', isCash: false));
      okOf(await app.records.renameType(type.id, '돌반지'));
    });

    test('기록이 있으면 지울 수 없고, 기록을 지우면 지울 수 있다', () async {
      final type = okOf(await app.records.addType('돌반지', isCash: false));
      final record = okOf(
        await app.records.save(draft(typeId: type.id, title: '한 돈')),
      );
      expect(
        codeOf(await app.records.deleteType(type.id)),
        FailureCode.recordTypeInUse,
      );
      okOf(await app.records.delete(record.id));
      okOf(await app.records.deleteType(type.id));
      expect(await types(), hasLength(4));
    });

    test('마지막 보이는 유형은 숨길 수 없고, 숨긴 것은 다시 보인다', () async {
      final all = await types();
      for (final type in all.skip(1)) {
        okOf(await app.records.setTypeHidden(type.id, hidden: true));
      }
      expect(
        codeOf(await app.records.setTypeHidden(all.first.id, hidden: true)),
        FailureCode.recordTypeLastVisible,
      );
      okOf(await app.records.setTypeHidden(all.last.id, hidden: false));
      expect((await types()).where((t) => !t.isHidden), hasLength(2));
    });
  });
}
