import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/gift/record/entity/builtin_record_types.dart';
import 'package:walk/domain/gift/record/entity/record_type.dart';
import 'package:walk/presentation/gift/common/format.dart';

void main() {
  final ko = lookupAppLocalizations(const Locale('ko'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('기본 유형은 화면 언어로, 이름을 바꾼 유형은 그 이름으로', () {
    const gift = RecordType(
      id: BuiltinRecordTypes.gift,
      name: '선물',
      isCash: false,
      isBuiltin: true,
      sortOrder: 0,
    );
    expect(gift.label(ko), '선물');
    expect(gift.label(en), 'Gift');
    expect(gift.copyWith(name: '생일 선물').label(en), '생일 선물');
  });

  test('세 자리마다 쉼표', () {
    expect(formatWon(ko, 0), '0원');
    expect(formatWon(ko, 999), '999원');
    expect(formatWon(ko, 1000), '1,000원');
    expect(formatWon(ko, 999900000000), '999,900,000,000원');
  });

  group('금액 칸', () {
    const formatter = AmountInputFormatter(maxDigits: 12);
    TextEditingValue type(String text, {int? cursor}) =>
        formatter.formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: cursor ?? text.length),
          ),
        );

    test('숫자만 남기고 다시 읽힌다', () {
      expect(type('50000').text, '50,000');
      expect(type('5만').text, '5');
      expect(type('').text, '');
      expect(type('0012').text, '12');
      expect(AmountInputFormatter.parse('50,000'), 50000);
      expect(AmountInputFormatter.parse(''), isNull);
    });

    test('가운데를 고쳐도 커서가 제자리다', () {
      // 1|2,345 에서 9 를 넣은 순간.
      final value = type('192,345', cursor: 2);
      expect(value.text, '192,345');
      expect(value.selection.end, 2);
      // 새로 생긴 쉼표 뒤로 간다.
      expect(type('1234', cursor: 1).selection.end, 2);
    });

    test('자릿수를 넘으면 앞의 값을 지킨다', () {
      const old = TextEditingValue(text: '1');
      expect(
        formatter.formatEditUpdate(old, TextEditingValue(text: '9' * 13)),
        old,
      );
    });
  });
}
