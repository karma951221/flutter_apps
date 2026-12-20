import 'dart:convert';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/chat/persona/import/persona_importer.dart';
import 'package:walk/domain/chat/persona/import/persona_source.dart';
import 'package:walk/domain/chat/persona/persona_settings.dart';
import 'package:walk/presentation/chat/persona/page/persona_import_page.dart';

import '../../../../support/fake_persona_import.dart';
import '../persona_import_harness.dart';

void main() {
  final h = PersonaImportHarness();

  setUp(() async {
    await h.setUp();
    getIt
      ..registerSingleton<PersonaSourceFetcher>(h.fetcher)
      ..registerSingleton<PersonaImporter>(h.importer)
      ..registerSingleton<PersonaSettings>(h.personaSettings);
  });
  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PersonaImportPage(),
                ),
              ),
              child: const Text('home'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  void reply(List<Map<String, Object?>> traits) =>
      h.model.replies.add(scriptedReply(jsonEncode({'traits': traits})));

  Finder start() => find.byKey(const Key('persona-import-start'));

  bool enabled(WidgetTester tester, Finder f) =>
      tester.widget<AppButton>(f).onPressed != null;

  testWidgets('첫 가져오기는 확인을 받고, 후보를 고르고 저장하면 닫힌다', (tester) async {
    reply([
      {'category': 'taste', 'text': '조용한 카페를 좋아한다', 'evidence': '카페 글'},
      {'category': 'avoid', 'text': '줄 서는 것을 싫어한다'},
    ]);
    await pump(tester);
    expect(enabled(tester, start()), isFalse);

    await tester.enterText(
      find.byKey(const Key('persona-import-link')),
      'blog.naver.com/karma',
    );
    await tester.pump();
    await tester.tap(start());
    await tester.pumpAndSettle();
    expect(find.text('글을 AI 로 보낼까요?'), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('가져오기')),
    );
    await tester.pumpAndSettle();

    expect(h.personaSettings.importConsented, isTrue);
    expect(find.text('조용한 카페를 좋아한다'), findsOneWidget);
    expect(find.textContaining('카페 글'), findsOneWidget);
    final avoid = tester.widget<Checkbox>(
      find.descendant(
        of: find.byKey(const Key('persona-import-candidate-1')),
        matching: find.byType(Checkbox),
      ),
    );
    expect(avoid.value, isFalse);
    expect(find.text('1개 저장'), findsOneWidget);

    await tester.tap(find.byKey(const Key('persona-import-candidate-1')));
    await tester.pump();
    expect(find.text('2개 저장'), findsOneWidget);
    await tester.tap(find.byKey(const Key('persona-import-save')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(h.persona.stored, hasLength(2));
    expect(find.text('home'), findsOneWidget);
    expect(find.text('2개를 저장했어요'), findsOneWidget);
  });

  testWidgets('받기 실패는 오류 배너', (tester) async {
    h.personaSettings.importConsented = true;
    h.fetcher.failure = PersonaFetchFailure.notFound;
    await pump(tester);

    await tester.enterText(
      find.byKey(const Key('persona-import-link')),
      'https://example.com',
    );
    await tester.pump();
    await tester.tap(start());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('persona-import-error')), findsOneWidget);
    expect(find.text('그 주소에서 글을 찾지 못했어요'), findsOneWidget);
  });

  testWidgets('키 · 동의가 없으면 안내하고 버튼이 꺼진다', (tester) async {
    h.settings.consentedVendor = null;
    await pump(tester);
    await tester.enterText(
      find.byKey(const Key('persona-import-link')),
      'https://example.com',
    );
    await tester.pump();
    expect(find.text('물어보기 키와 전송 동의가 있어야 가져올 수 있어요.'), findsOneWidget);
    expect(enabled(tester, start()), isFalse);
  });

  testWidgets('글 붙여넣기 · 후보가 없으면 안내와 [다시]', (tester) async {
    h.personaSettings.importConsented = true;
    await pump(tester);

    await tester.tap(find.text('글'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('persona-import-text')),
      '오늘 일기',
    );
    await tester.pump();
    await tester.tap(start());
    await tester.pumpAndSettle();

    expect(find.text('글에서 성향을 찾지 못했어요'), findsOneWidget);
    await tester.tap(find.byKey(const Key('persona-import-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('persona-import-text')), findsOneWidget);
    expect(h.fetcher.urls, isEmpty);
  });
}
