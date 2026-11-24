import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';

import '../../../support/schedule_fakes.dart';

void main() {
  final work = eventCategory('work');

  test('있는 분류는 그것', () {
    expect(
      {kDefaultCategoryId: defaultCategory, 'work': work}.of('work'),
      work,
    );
  });

  test('없어진 분류는 기본 분류', () {
    expect({kDefaultCategoryId: defaultCategory}.of('gone'), defaultCategory);
  });

  test('기본 분류만 지울 수 없다', () {
    expect(defaultCategory.deletable, isFalse);
    expect(defaultCategory.copyWith(isDefault: false).deletable, isFalse);
    expect(work.deletable, isTrue);
    expect(work.copyWith(isDefault: true).deletable, isFalse);
  });

  test('기본 분류도 못 찾으면 이름 없는 기본 분류', () {
    final c = <String, EventCategory>{}.of('gone');
    expect(c.id, kDefaultCategoryId);
    expect(c.isDefault, isTrue);
    expect(c.visible, isTrue);
  });
}
