import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/schedule/entity/event_category.dart';
import 'package:walk/presentation/schedule/cubit/categories_cubit.dart';
import 'package:walk/presentation/schedule/page/categories_page.dart';
import 'package:walk/presentation/schedule/widget/category_color_picker.dart';

import '../../../support/schedule_fakes.dart';
import '../schedule_test_app.dart';

void main() {
  late FakeScheduleRepository repo;
  late SpyScheduleUseCase useCase;

  setUp(() {
    repo = FakeScheduleRepository();
    useCase = SpyScheduleUseCase(repo);
    getIt.registerFactory(() => CategoriesCubit(useCase, SeqIds()));
  });
  tearDown(() async {
    await repo.close();
    await getIt.reset();
  });

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('ko'),
    bool dark = false,
    double textScale = 1,
  }) async {
    await pumpScheduleApp(
      tester,
      Builder(
        builder: (context) => AppButton.primary(
          label: '열기',
          onPressed: () => unawaited(CategoriesPage.open(context)),
        ),
      ),
      locale: locale,
      dark: dark,
      textScale: textScale,
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  Finder row(String name) => find.widgetWithText(AppSwitchTile, name);
  Future<void> openActions(WidgetTester tester, String name) async {
    await tester.longPress(find.text(name));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('분류마다 이름 · 보이기 스위치 — 이름 없는 기본 분류는 "내 일정"', (tester) async {
    repo.storedCategories = [
      defaultCategory,
      eventCategory('work', visible: false),
    ];
    await open(tester);
    expect(find.text('분류 관리'), findsOneWidget);
    expect(tester.widget<AppSwitchTile>(row('내 일정')).value, isTrue);
    expect(tester.widget<AppSwitchTile>(row('업무')).value, isFalse);
    expect(find.textContaining('길게 누르면'), findsOneWidget);
  });

  testWidgets('행을 누르면 숨기고 다시 보인다 — 미리 알림도 다시 맞춘다', (tester) async {
    repo.storedCategories = [defaultCategory, eventCategory('work')];
    await open(tester);
    await tap(tester, find.text('업무'));
    expect(repo.storedCategories.last.visible, isFalse);
    expect(tester.widget<AppSwitchTile>(row('업무')).value, isFalse);
    expect(useCase.syncs, 1);
    await tap(tester, find.text('업무'));
    expect(repo.storedCategories.last.visible, isTrue);
  });

  testWidgets('숨기지 못하면 오류 스낵바, 스위치는 그대로', (tester) async {
    repo.storedCategories = [defaultCategory, eventCategory('work')];
    await open(tester);
    repo.writeFailure = Exception('io');
    await tap(tester, find.text('업무'));
    expect(find.text('분류를 저장하지 못했어요. 다시 시도해 주세요'), findsOneWidget);
    expect(tester.widget<AppSwitchTile>(row('업무')).value, isTrue);
  });

  testWidgets('기본 분류에는 지우기가 없다(이름을 바꿔도)', (tester) async {
    repo.storedCategories = [
      defaultCategory.copyWith(name: '집'),
      eventCategory('work'),
    ];
    await open(tester);
    await openActions(tester, '집');
    expect(find.text('고치기'), findsOneWidget);
    expect(find.text('지우기'), findsNothing);
    await tap(tester, find.byType(ModalBarrier).last);

    await openActions(tester, '업무');
    expect(find.text('지우기'), findsOneWidget);
  });

  testWidgets('지우기 — 확인 뒤에만, 그 일정은 기본 분류로', (tester) async {
    repo
      ..storedCategories = [
        defaultCategory.copyWith(name: '집'),
        eventCategory('work'),
      ]
      ..stored.add(
        scheduleEvent(
          eventContent(categoryId: 'work', start: DateTime(2026, 11, 25)),
        ),
      );
    await open(tester);

    await openActions(tester, '업무');
    await tap(tester, find.text('지우기'));
    expect(find.text('분류를 지울까요?'), findsOneWidget);
    expect(find.textContaining('‘집’'), findsOneWidget);
    await tap(tester, find.text('취소'));
    expect(repo.storedCategories, hasLength(2));

    await openActions(tester, '업무');
    await tap(tester, find.text('지우기'));
    await tap(tester, find.widgetWithText(TextButton, '지우기'));
    expect(find.text('분류를 지웠어요'), findsOneWidget);
    expect(find.text('업무'), findsNothing);
    expect(repo.stored.single.content.categoryId, kDefaultCategoryId);
  });

  testWidgets('지우기 — 기본 분류가 숨겨져 있을 때만 그렇다고 말한다', (tester) async {
    const note = '그 분류는 지금 숨겨져 있어 일정 화면에 보이지 않아요. 알림은 와요.';
    repo.storedCategories = [defaultCategory, eventCategory('work')];
    await open(tester);
    await openActions(tester, '업무');
    await tap(tester, find.text('지우기'));
    expect(find.textContaining(note), findsNothing);
    await tap(tester, find.text('취소'));

    await tap(tester, find.text('내 일정'));
    await openActions(tester, '업무');
    await tap(tester, find.text('지우기'));
    expect(find.textContaining('‘내 일정’ 분류로 옮겨요.\n$note'), findsOneWidget);
  });

  testWidgets('지우지 못하면 오류 스낵바', (tester) async {
    repo.storedCategories = [defaultCategory, eventCategory('work')];
    await open(tester);
    repo.writeFailure = Exception('io');
    await openActions(tester, '업무');
    await tap(tester, find.text('지우기'));
    await tap(tester, find.widgetWithText(TextButton, '지우기'));
    expect(find.text('분류를 지우지 못했어요. 다시 시도해 주세요'), findsOneWidget);
    expect(find.text('업무'), findsOneWidget);
  });

  final nameField = find.byKey(const Key('category-name'));
  final save = find.widgetWithText(AppButton, '저장');
  AppButton saveButton(WidgetTester tester) => tester.widget<AppButton>(save);

  testWidgets('새 분류 — 이름이 있어야 저장, 안 쓴 색이 골라져 있다', (tester) async {
    await open(tester);
    await tap(tester, find.text('새 분류'));
    expect(saveButton(tester).onPressed, isNull);
    expect(
      tester
          .widget<CategoryColorPicker>(find.byType(CategoryColorPicker))
          .selected,
      1,
    );

    await tester.enterText(nameField, '   ');
    await tester.pump();
    expect(saveButton(tester).onPressed, isNull);

    await tester.enterText(nameField, '운동');
    await tester.pump();
    await tap(tester, find.bySemanticsLabel('초록'));
    await tap(tester, save);
    expect(nameField, findsNothing);
    expect(row('운동'), findsOneWidget);
    expect(repo.storedCategories.last.color, 2);
  });

  testWidgets('이름은 20자까지', (tester) async {
    await open(tester);
    await tap(tester, find.text('새 분류'));
    await tester.enterText(nameField, '가' * 25);
    await tester.pump();
    await tap(tester, save);
    expect(repo.storedCategories.last.name, '가' * 20);
  });

  testWidgets('고치기 — 이름 · 색이 채워져 있고 저장하면 목록에', (tester) async {
    repo.storedCategories = [
      defaultCategory,
      eventCategory('work', color: 3, visible: false),
    ];
    await open(tester);
    await openActions(tester, '업무');
    await tap(tester, find.text('고치기'));
    expect(find.text('분류 고치기'), findsOneWidget);
    expect(tester.widget<TextField>(nameField).controller!.text, '업무');
    await tester.enterText(nameField, '회사');
    await tester.pump();
    await tap(tester, save);
    expect(row('회사'), findsOneWidget);
    expect(repo.storedCategories.last.color, 3);
    expect(repo.storedCategories.last.visible, isFalse);
  });

  testWidgets('기본 분류는 이름을 바꿀 수 있고, 비우면 "내 일정"으로 돌아간다', (tester) async {
    await open(tester);
    await openActions(tester, '내 일정');
    await tap(tester, find.text('고치기'));
    expect(tester.widget<TextField>(nameField).controller!.text, isEmpty);
    await tester.enterText(nameField, '집');
    await tester.pump();
    await tap(tester, save);
    expect(row('집'), findsOneWidget);

    await openActions(tester, '집');
    await tap(tester, find.text('고치기'));
    await tester.enterText(nameField, '');
    await tester.pump();
    await tap(tester, save);
    expect(row('내 일정'), findsOneWidget);
    expect(repo.storedCategories.single, defaultCategory);
  });

  testWidgets('저장하지 못하면 시트에 남고 까닭을 말한다 — 쓴 이름을 잃지 않는다', (tester) async {
    await open(tester);
    await tap(tester, find.text('새 분류'));
    await tester.enterText(nameField, '운동');
    await tester.pump();
    repo.writeFailure = Exception('io');
    await tap(tester, save);
    expect(find.text('분류를 저장하지 못했어요. 다시 시도해 주세요'), findsOneWidget);
    expect(tester.widget<TextField>(nameField).controller!.text, '운동');

    repo.writeFailure = null;
    await tap(tester, save);
    expect(nameField, findsNothing);
    expect(repo.storedCategories.where((c) => c.name == '운동'), hasLength(1));
  });

  testWidgets('못 읽으면 안내 · 다시 시도', (tester) async {
    repo.categoryFailure = Exception('io');
    await open(tester);
    expect(find.text('분류를 불러오지 못했어요'), findsOneWidget);
    repo.categoryFailure = null;
    await tap(tester, find.text('다시 시도'));
    expect(row('내 일정'), findsOneWidget);
  });

  for (final locale in const ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('360dp · 1.3배에서 넘치지 않는다($locale, dark: $dark)', (
        tester,
      ) async {
        repo.storedCategories = [
          defaultCategory,
          eventCategory('work', name: '가나다라마바사아자차카타파하거너더러머버'),
        ];
        await open(tester, locale: Locale(locale), dark: dark, textScale: 1.3);
        expect(tester.takeException(), isNull);
        await tap(tester, find.byIcon(Icons.add));
        expect(find.byType(CategoryColorPicker), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
