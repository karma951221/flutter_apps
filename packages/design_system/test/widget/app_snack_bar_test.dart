import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/app_theme_contrast_test.dart' show contrast;

void main() {
  /// [show] 를 눌러 스낵바를 띄울 수 있는 앱을 그린다.
  Future<void> pumpApp(
    WidgetTester tester,
    void Function(BuildContext context) show, {
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => show(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  SnackBar snackBar(WidgetTester tester) =>
      tester.widget<SnackBar>(find.byType(SnackBar));

  /// 보이는 카드의 바탕색.
  Color? cardColor(WidgetTester tester) => tester
      .widget<Material>(
        find
            .descendant(
              of: find.byType(AppSnackBarCard),
              matching: find.byType(Material),
            )
            .first,
      )
      .color;

  AppStatusColors statusColors(WidgetTester tester) =>
      AppStatusColors.of(tester.element(find.byType(SnackBar)));

  group('유형', () {
    const icons = {
      AppSnackBarType.info: Icons.info_outline,
      AppSnackBarType.success: Icons.check_circle_outline,
      AppSnackBarType.warning: Icons.warning_amber_rounded,
      AppSnackBarType.error: Icons.error_outline,
    };

    for (final type in AppSnackBarType.values) {
      testWidgets('$type — 고유 아이콘과 유형 색으로 그린다', (tester) async {
        await pumpApp(
          tester,
          (context) => AppSnackBar.show(context, message: '안내', type: type),
        );

        final colors = statusColors(tester).forStatus(type);
        expect(cardColor(tester), colors.background);
        final icon = tester.widget<Icon>(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.byIcon(icons[type]!),
          ),
        );
        expect(icon.color, colors.foreground);
        final text = tester.widget<Text>(find.text('안내'));
        expect(text.style?.color, colors.foreground);
      });
    }

    testWidgets('유형을 안 주면 info 다(하위 호환)', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.show(context, message: '안내'),
      );

      expect(find.byIcon(Icons.info_outline), findsOneWidget);
      expect(cardColor(tester), statusColors(tester).info.background);
    });

    testWidgets('편의 메서드는 해당 유형으로 띄운다', (tester) async {
      final calls = <(AppSnackBarType, void Function(BuildContext))>[
        (AppSnackBarType.info, (c) => AppSnackBar.info(c, message: 'm')),
        (AppSnackBarType.success, (c) => AppSnackBar.success(c, message: 'm')),
        (AppSnackBarType.warning, (c) => AppSnackBar.warning(c, message: 'm')),
        (AppSnackBarType.error, (c) => AppSnackBar.error(c, message: 'm')),
      ];
      for (final (type, call) in calls) {
        await pumpApp(tester, call);
        expect(
          cardColor(tester),
          statusColors(tester).forStatus(type).background,
          reason: '$type',
        );
      }
    });

    test('네 유형의 배경색은 테마마다 서로 다르다', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        final colors = theme.extension<AppStatusColors>()!;
        final backgrounds = AppSnackBarType.values
            .map((t) => colors.forStatus(t).background)
            .toSet();
        expect(backgrounds, hasLength(4));
      }
    });

    test('네 유형 모두 라이트 · 다크에서 글자 대비 AA(4.5:1)를 넘는다', () {
      for (final (name, theme) in [
        ('light', AppTheme.light()),
        ('dark', AppTheme.dark()),
        // walk 처럼 시드를 바꿔도 유지돼야 한다.
        ('walk light', AppTheme.light(seedColor: const Color(0xFF1D9E75))),
        ('walk dark', AppTheme.dark(seedColor: const Color(0xFF1D9E75))),
      ]) {
        final colors = theme.extension<AppStatusColors>()!;
        for (final type in AppSnackBarType.values) {
          final c = colors.forStatus(type);
          expect(
            contrast(c.foreground, c.background),
            greaterThan(4.5),
            reason: '$name $type',
          );
        }
      }
    });

    testWidgets('AppStatusColors 확장이 없는 테마에서도 색을 정한다', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.error(context, message: '안내'),
        theme: ThemeData(useMaterial3: true),
      );
      expect(cardColor(tester), isNotNull);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });
  });

  group('닫기', () {
    testWidgets('오른쪽 끝의 X 를 누르면 닫힌다', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.show(context, message: '안내'),
      );

      final close = find.byIcon(Icons.close);
      expect(close, findsOneWidget);
      expect(
        tester.getCenter(close).dx,
        greaterThan(tester.getCenter(find.text('안내')).dx),
      );

      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('X 아이콘은 유형 글자색을 따른다', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.success(context, message: '안내'),
      );
      final close = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.close),
      );
      expect(close.color, statusColors(tester).success.foreground);
    });

    testWidgets('좌우로 밀어서 닫는다', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.show(context, message: '안내'),
      );

      expect(snackBar(tester).dismissDirection, DismissDirection.horizontal);

      await tester.drag(find.text('안내'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('오른쪽으로 밀어도 닫힌다', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.show(context, message: '안내'),
      );

      await tester.drag(find.text('안내'), const Offset(600, 0));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('액션이 있어도 메시지 · 액션 · X 가 겹치지 않고 차례로 놓인다', (tester) async {
      var undone = false;
      await pumpApp(
        tester,
        (context) => AppSnackBar.success(
          context,
          message: '기록을 휴지통으로 옮겼어요',
          actionLabel: '되돌리기',
          onAction: () => undone = true,
        ),
      );

      final message = tester.getRect(find.text('기록을 휴지통으로 옮겼어요'));
      final action = tester.getRect(find.text('되돌리기'));
      final close = tester.getRect(find.byIcon(Icons.close));
      expect(message.right, lessThanOrEqualTo(action.left));
      expect(action.right, lessThanOrEqualTo(close.left));

      final actionWidget = tester.widget<SnackBarAction>(
        find.byType(SnackBarAction),
      );
      expect(actionWidget.textColor, statusColors(tester).success.foreground);

      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(undone, isTrue);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  testWidgets('duration 을 주면 그만큼만 보인다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => AppSnackBar.info(
                context,
                message: '한 번 더',
                duration: const Duration(seconds: 2),
              ),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pump();
    expect(
      tester.widget<SnackBar>(find.byType(SnackBar)).duration,
      const Duration(seconds: 2),
    );
  });

  group('동작 버튼이 있는 스낵바', () {
    testWidgets('persist: false 면 시간이 지나 닫히고 closed 로 알린다', (tester) async {
      SnackBarClosedReason? reason;
      await pumpApp(
        tester,
        (context) => AppSnackBar.show(
          context,
          message: '안내',
          actionLabel: '되돌리기',
          onAction: () {},
          persist: false,
        ).closed.then((r) => reason = r),
      );

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(reason, SnackBarClosedReason.timeout);
    });

    testWidgets('persist 를 안 주면 저절로 닫히지 않는다', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.show(
          context,
          message: '안내',
          actionLabel: '되돌리기',
          onAction: () {},
        ),
      );

      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('detail', () {
    testWidgets('메시지 아래 작은 글씨(bodySmall)의 보조 줄로 그린다', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.show(
          context,
          message: '답을 받지 못했어요',
          detail: 'HTTP 400 · invalid_request_error',
          type: AppSnackBarType.error,
        ),
      );

      final message = find.text('답을 받지 못했어요');
      final detail = find.text('HTTP 400 · invalid_request_error');
      expect(message, findsOneWidget);
      expect(detail, findsOneWidget);
      expect(
        tester.getTopLeft(detail).dy,
        greaterThan(tester.getTopLeft(message).dy),
      );
      final theme = Theme.of(tester.element(detail));
      final style = tester.widget<Text>(detail).style;
      expect(style?.fontSize, theme.textTheme.bodySmall?.fontSize);
      expect(
        style?.color,
        statusColors(tester).forStatus(AppSnackBarType.error).foreground,
      );
    });

    testWidgets('없으면 메시지 한 줄뿐', (tester) async {
      await pumpApp(
        tester,
        (context) => AppSnackBar.show(context, message: '안내'),
      );

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.byType(Column),
        ),
        findsNothing,
      );
    });
  });

  group('자리', () {
    /// 스낵바 카드(보이는 것)의 사각형.
    Rect card(WidgetTester tester) => tester.getRect(
      find
          .descendant(
            of: find.byType(AppSnackBarCard),
            matching: find.byType(Material),
          )
          .first,
    );

    testWidgets('FAB 이 있으면 스낵바는 맨 아래에 앉고 FAB 이 그 위로 비킨다', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            floatingActionButton: FloatingActionButton(
              onPressed: () {},
              child: const Icon(Icons.add),
            ),
            bottomNavigationBar: NavigationBar(
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home), label: 'a'),
                NavigationDestination(icon: Icon(Icons.star), label: 'b'),
              ],
            ),
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => AppSnackBar.success(context, message: '저장했어요'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      final fabBefore = tester.getRect(find.byType(FloatingActionButton));
      final nav = tester.getRect(find.byType(NavigationBar));

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final snack = card(tester);
      final fab = tester.getRect(find.byType(FloatingActionButton));
      expect(fab.overlaps(snack), isFalse, reason: '$fab ∩ $snack');
      expect(snack.overlaps(nav), isFalse, reason: '$snack ∩ $nav');
      // 하단 탭 바로 위(여백만큼) — FAB 위 허공이 아니다.
      expect(nav.top - snack.bottom, lessThanOrEqualTo(AppSpacing.md));
      expect(fab.bottom, lessThan(snack.top));
      expect(fab.right, fabBefore.right);

      // 닫히면 FAB 이 제자리로.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(FloatingActionButton)), fabBefore);
    });

    testWidgets('하단 바 없이도 시스템 내비 여백 위에 앉는다', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            padding: EdgeInsets.only(bottom: 24),
            viewPadding: EdgeInsets.only(bottom: 24),
          ),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => AppSnackBar.info(context, message: '안내'),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(card(tester).bottom, lessThanOrEqualTo(640 - 24));
    });
  });

  group('AppSnackBarArea', () {
    Rect card(WidgetTester tester) => tester.getRect(
      find
          .descendant(
            of: find.byType(AppSnackBarCard),
            matching: find.byType(Material),
          )
          .first,
    );

    const barKey = Key('input-bar');

    /// 앱바 동작(영역 바깥 context)과 목록(영역 안 context), 아래 입력 줄이 있는 화면.
    Widget screen({bool showArea = true}) => Scaffold(
      appBar: AppBar(
        actions: [
          Builder(
            builder: (context) => IconButton(
              tooltip: 'outside',
              icon: const Icon(Icons.info),
              onPressed: () => AppSnackBar.info(context, message: '바깥'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: showArea
                ? AppSnackBarArea(
                    child: Builder(
                      builder: (context) => TextButton(
                        onPressed: () =>
                            AppSnackBar.info(context, message: '안'),
                        child: const Text('inside'),
                      ),
                    ),
                  )
                : const SizedBox.expand(),
          ),
          const SizedBox(key: barKey, height: 56, width: double.infinity),
        ],
      ),
    );

    Future<void> pumpScreen(WidgetTester tester, Widget home) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: home));
    }

    testWidgets('영역 안에서 띄우면 입력 줄 위에 앉는다', (tester) async {
      await pumpScreen(tester, screen());
      await tester.tap(find.text('inside'));
      await tester.pumpAndSettle();

      final bar = tester.getRect(find.byKey(barKey));
      final snack = card(tester);
      expect(snack.overlaps(bar), isFalse, reason: '$snack ∩ $bar');
      expect(bar.top - snack.bottom, lessThanOrEqualTo(AppSpacing.md));
    });

    testWidgets('같은 라우트의 바깥 context 로 띄워도 영역으로 온다', (tester) async {
      await pumpScreen(tester, screen());
      await tester.tap(find.byTooltip('outside'));
      await tester.pumpAndSettle();

      expect(find.text('바깥'), findsOneWidget);
      final bar = tester.getRect(find.byKey(barKey));
      expect(card(tester).overlaps(bar), isFalse);
    });

    testWidgets('영역이 오프스테이지면(가려진 탭) 평소 메신저로 띄운다', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: IndexedStack(
            index: 1,
            children: [
              const AppSnackBarArea(child: SizedBox.expand()),
              Builder(
                builder: (context) => TextButton(
                  onPressed: () => AppSnackBar.info(context, message: '보이는 탭'),
                  child: const Text('open'),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('보이는 탭'), findsOneWidget);
      final snack = find.byType(SnackBar);
      expect(
        find.descendant(of: find.byType(AppSnackBarArea), matching: snack),
        findsNothing,
      );
    });

    testWidgets('다른 라우트의 영역으로는 보내지 않는다(닫히는 화면에 잃지 않게)', (tester) async {
      late BuildContext homeContext;
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            homeContext = context;
            return const Scaffold(body: SizedBox.expand());
          },
        ),
      );
      unawaited(
        Navigator.of(
          homeContext,
        ).push(MaterialPageRoute<void>(builder: (_) => screen())),
      );
      await tester.pumpAndSettle();

      // 편집 화면이 닫히며 아래 화면에서 띄운다.
      Navigator.of(homeContext).pop();
      AppSnackBar.success(homeContext, message: '저장했어요');
      await tester.pumpAndSettle();

      expect(find.byType(AppSnackBarArea), findsNothing);
      expect(find.text('저장했어요'), findsOneWidget);
    });

    testWidgets('그 위 시트에서 닫으며 띄우면 아래 화면의 영역으로 온다', (tester) async {
      await pumpScreen(tester, screen());
      final inside = tester.element(find.text('inside'));
      unawaited(
        showModalBottomSheet<void>(
          context: inside,
          builder: (sheet) => TextButton(
            onPressed: () {
              Navigator.of(sheet).pop();
              AppSnackBar.success(sheet, message: '정리했어요');
            },
            child: const Text('done'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('done'));
      await tester.pumpAndSettle();

      expect(find.text('정리했어요'), findsOneWidget);
      final bar = tester.getRect(find.byKey(barKey));
      expect(card(tester).overlaps(bar), isFalse);
    });
  });
}
