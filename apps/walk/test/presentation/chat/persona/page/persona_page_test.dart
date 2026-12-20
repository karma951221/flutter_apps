import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/persona/persona_learner.dart';
import 'package:walk/domain/chat/persona/persona_repository.dart';
import 'package:walk/domain/chat/persona/persona_settings.dart';
import 'package:walk/domain/chat/persona/persona_trait.dart';
import 'package:walk/presentation/chat/persona/page/persona_page.dart';

import '../../../../support/diary_fixtures.dart';
import '../../../../support/fake_persona.dart';

class _MockLearner extends Mock implements PersonaLearner {}

final _now = DateTime(2026, 12, 19, 9);

PersonaTrait _trait(
  int id,
  String text, {
  PersonaCategory category = PersonaCategory.style,
  int strength = 2,
}) => PersonaTrait(
  id: id,
  category: category,
  text: text,
  strength: strength,
  evidenceCount: strength,
  createdAt: _now,
  lastSeenAt: _now,
);

void main() {
  late FakePersonaRepository repo;
  late FakePersonaSettings settings;
  late _MockLearner learner;

  setUp(() {
    repo = FakePersonaRepository();
    settings = FakePersonaSettings();
    learner = _MockLearner();
    when(() => learner.setEnabled(any())).thenAnswer((inv) async {
      settings.learn = inv.positionalArguments.first as bool;
    });
    getIt
      ..registerSingleton<Clock>(MutableClock(_now))
      ..registerSingleton<PersonaRepository>(repo)
      ..registerSingleton<PersonaSettings>(settings)
      ..registerSingleton<PersonaLearner>(learner);
  });

  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PersonaPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('비어 있으면 안내를 보이고 모두 지우기는 없다', (tester) async {
    await pump(tester);

    expect(find.byType(AppPlaceholder), findsOneWidget);
    expect(find.byKey(const Key('persona-delete-all')), findsNothing);
  });

  testWidgets('분류별로 묶어 보이고, 아직 한 번뿐인 건 확인 중으로 표시한다', (tester) async {
    repo.stored.addAll([
      _trait(1, '결론부터 짧게'),
      _trait(2, '매운 음식을 좋아함', category: PersonaCategory.taste, strength: 1),
    ]);
    await pump(tester);

    expect(find.byType(AppSectionHeader), findsNWidgets(2));
    expect(find.text('결론부터 짧게'), findsOneWidget);
    final pending = find.descendant(
      of: find.byKey(const Key('persona-trait-2')),
      matching: find.textContaining('확인 중'),
    );
    expect(pending, findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('persona-trait-1')),
        matching: find.textContaining('확인 중'),
      ),
      findsNothing,
    );
  });

  testWidgets('지우면 다시 배우지 않게 기억하고, 되돌리면 살린다', (tester) async {
    repo.stored.add(_trait(1, '결론부터 짧게'));
    await pump(tester);

    await tester.tap(find.byKey(const Key('persona-delete-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('persona-trait-1')), findsNothing);
    expect(settings.forgotten, [personaTextKey('결론부터 짧게')]);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('persona-trait-1')), findsOneWidget);
    expect(settings.forgotten, isEmpty);
  });

  testWidgets('모두 지우기는 확인을 받고 지운다', (tester) async {
    repo.stored.addAll([_trait(1, '가'), _trait(2, '나')]);
    await pump(tester);

    await tester.tap(find.byKey(const Key('persona-delete-all')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('삭제')),
    );
    await tester.pumpAndSettle();

    expect(repo.stored, isEmpty);
    expect(find.byType(AppPlaceholder), findsOneWidget);
  });

  testWidgets('스위치를 끄면 배우기를 끈다', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('persona-learn')));
    await tester.pumpAndSettle();

    verify(() => learner.setEnabled(false)).called(1);
    expect(settings.learn, isFalse);
  });
}
