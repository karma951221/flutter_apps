import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/core/alarm_ring_listener.dart';
import 'package:walk/core/ring_screen.dart';

void main() {
  late StreamController<Set<int>> ringing;
  late GlobalKey<NavigatorState> key;
  late AlarmRingListener listener;

  setUp(() {
    ringing = StreamController<Set<int>>();
    key = GlobalKey<NavigatorState>();
    listener = AlarmRingListener(
      navigatorKey: key,
      ringing: ringing.stream,
      routeFor: (id) => MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('ring $id'),
          ),
        ),
      ),
    )..start();
  });
  tearDown(() async {
    await listener.dispose();
    await ringing.close();
  });

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(navigatorKey: key, home: const Text('home')),
  );

  testWidgets('울리기 시작하면 한 번만 띄우고, 밖에서 끄면 걷는다', (tester) async {
    await pumpApp(tester);

    ringing.add({312});
    await tester.pumpAndSettle();
    expect(find.text('ring 312'), findsOneWidget);

    ringing.add({312});
    await tester.pumpAndSettle();
    expect(find.text('ring 312'), findsOneWidget);

    ringing.add({});
    await tester.pumpAndSettle();
    expect(find.text('ring 312'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('화면에서 먼저 닫으면 끝났다는 값이 와도 더 닫지 않는다', (tester) async {
    await pumpApp(tester);
    ringing.add({312});
    await tester.pumpAndSettle();

    await tester.tap(find.text('ring 312'));
    await tester.pumpAndSettle();
    ringing.add({});
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('같은 회차가 다시 울리면(스누즈 뒤) 다시 띄운다', (tester) async {
    await pumpApp(tester);
    ringing
      ..add({312})
      ..add({});
    await tester.pumpAndSettle();
    ringing.add({312});
    await tester.pumpAndSettle();

    expect(find.text('ring 312'), findsOneWidget);
  });

  testWidgets('가려진 울림 화면이 끝나면 그것만 걷는다', (tester) async {
    await pumpApp(tester);
    ringing.add({100});
    await tester.pumpAndSettle();
    ringing.add({100, 200});
    await tester.pumpAndSettle();

    ringing.add({200});
    await tester.pumpAndSettle();
    expect(find.text('ring 200').hitTestable(), findsOneWidget);

    // 100 이 남아 있었다면 200 을 닫은 뒤 드러난다.
    ringing.add({});
    await tester.pumpAndSettle();
    expect(find.text('home').hitTestable(), findsOneWidget);
    expect(find.textContaining('ring').hitTestable(), findsNothing);
  });

  testWidgets('내비게이터가 생기기 전 값은 첫 프레임 뒤에 반영한다', (tester) async {
    ringing.add({7});
    await tester.pump();
    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('ring 7'), findsOneWidget);
  });

  testWidgets('첫 프레임 전에 울림이 시작됐다 끝났으면 화면을 띄우지 않는다', (tester) async {
    ringing
      ..add({7})
      ..add({});
    await tester.pump();
    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('ring 7'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('start 를 두 번 해도 한 번만 구독한다', (tester) async {
    await pumpApp(tester);

    // 단일 구독 스트림이라 두 번 구독하면 StateError 가 난다.
    listener.start();
    ringing.add({312});
    await tester.pumpAndSettle();

    expect(find.text('ring 312'), findsOneWidget);
  });

  testWidgets('dispose 뒤에는 새 울림에 반응하지 않는다', (tester) async {
    await pumpApp(tester);
    unawaited(listener.dispose());
    await tester.pump();

    ringing.add({312});
    await tester.pumpAndSettle();

    expect(find.text('ring 312'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  group('앱으로 돌아올 때 안전망', () {
    late Set<int> native;
    late AlarmRingListener guarded;

    setUp(() async {
      // 바깥 setUp 의 리스너는 쓰지 않는다(같은 스트림을 두 번 구독할 수 없다).
      await listener.dispose();
      native = {};
      ringing = StreamController<Set<int>>();
      guarded = AlarmRingListener(
        navigatorKey: key,
        ringing: ringing.stream,
        isRinging: (id) async => native.contains(id),
        routeFor: (id) => MaterialPageRoute<void>(
          builder: (context) => Scaffold(body: Text('ring $id')),
        ),
      )..start();
    });
    tearDown(() => guarded.dispose());

    void goHome(WidgetTester tester) {
      for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    void comeBack(WidgetTester tester) {
      for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    testWidgets('돌아왔을 때 이미 안 울리는 알람의 울림 화면을 걷는다', (tester) async {
      await pumpApp(tester);
      native.add(312);
      ringing.add({312});
      await tester.pumpAndSettle();
      goHome(tester);

      // 끝났다는 값이 오지 않은 채 밖에서 꺼졌다.
      native.remove(312);
      comeBack(tester);
      await tester.pumpAndSettle();

      expect(find.text('ring 312'), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('돌아왔을 때 아직 울리는 알람의 화면은 둔다', (tester) async {
      await pumpApp(tester);
      native.add(312);
      ringing.add({312});
      await tester.pumpAndSettle();
      goHome(tester);

      comeBack(tester);
      await tester.pumpAndSettle();

      expect(find.text('ring 312'), findsOneWidget);
    });

    testWidgets('안전망이 걷은 뒤 늦게 온 같은 울림 값으로 다시 띄우지 않는다', (tester) async {
      await pumpApp(tester);
      native.add(312);
      ringing.add({312});
      await tester.pumpAndSettle();
      goHome(tester);
      native.remove(312);
      comeBack(tester);
      await tester.pumpAndSettle();

      ringing.add({312});
      await tester.pumpAndSettle();
      expect(find.text('ring 312'), findsNothing);

      // 끝났다는 값 뒤에 다시 울리면(스누즈 뒤) 다시 띄운다.
      ringing
        ..add({})
        ..add({312});
      await tester.pumpAndSettle();
      expect(find.text('ring 312'), findsOneWidget);
    });
  });

  group('RingScreen', () {
    late RingScreen screen;
    late List<bool> changes;

    setUp(() async {
      await listener.dispose();
      await ringing.close();
      ringing = StreamController<Set<int>>();
      screen = RingScreen();
      changes = [];
      screen.addListener(() => changes.add(screen.value));
      listener = AlarmRingListener(
        navigatorKey: key,
        ringing: ringing.stream,
        screen: screen,
        routeFor: (id) => MaterialPageRoute<void>(
          builder: (_) => Scaffold(body: Text('ring $id')),
        ),
      )..start();
    });

    testWidgets('띄우면 켜고, 밖에서 끄면 끈다', (tester) async {
      await pumpApp(tester);
      ringing.add({1});
      await tester.pumpAndSettle();
      expect(changes, [true]);
      ringing.add({});
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
    });

    testWidgets('화면에서 닫아도 끈다 — 늦은 값이 다시 켜지 않는다', (tester) async {
      await pumpApp(tester);
      ringing.add({1});
      await tester.pumpAndSettle();
      key.currentState!.pop();
      await tester.pumpAndSettle();
      ringing.add({1});
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
    });

    testWidgets('다른 화면 아래에 깔려 있다 걷혀도 끈다', (tester) async {
      await pumpApp(tester);
      ringing.add({1});
      await tester.pumpAndSettle();
      unawaited(
        key.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const Text('위')),
        ),
      );
      await tester.pumpAndSettle();
      ringing.add({});
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
      expect(find.text('위'), findsOneWidget);
    });

    testWidgets('둘 중 하나만 끝나면 켜진 채다', (tester) async {
      await pumpApp(tester);
      ringing.add({1, 2});
      await tester.pumpAndSettle();
      ringing.add({2});
      await tester.pumpAndSettle();
      expect(changes, [true]);
      ringing.add({});
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
    });

    testWidgets('내비게이터가 생기기 전에 온 울림도 켠다', (tester) async {
      ringing.add({1});
      await tester.pump();
      expect(screen.value, isTrue);
      await pumpApp(tester);
      await tester.pumpAndSettle();
      expect(find.text('ring 1'), findsOneWidget);
      expect(changes, [true]);
    });
  });
}
