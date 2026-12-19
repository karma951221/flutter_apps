import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_repository.dart';
import 'package:walk/presentation/translate/page/translate_search_page.dart';

import '../../../support/translate_fakes.dart';

Translation _t(String id, String tr) => Translation(
  id: id,
  createdAt: DateTime(2026, 12, 18),
  photoPath: '/nope/$id.jpg',
  rect: TranslateRect.full,
  targetLang: 'ko',
  model: 'm',
  status: TranslationStatus.done,
  lines: [TranslationLine.item(orig: 'x$id', tr: tr)],
);

void main() {
  setUp(() {
    getIt.registerSingleton<TranslationRepository>(
      FakeTranslationRepository()
        ..put(_t('a', '우육면'))
        ..put(_t('b', '풋콩')),
    );
  });

  tearDown(() => getIt.reset());

  testWidgets('검색어가 들어간 번역만, 없으면 안내', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TranslateSearchPage(),
      ),
    );
    await tester.pump();
    expect(find.byType(ListTile), findsNothing);

    await tester.enterText(
      find.byKey(const Key('translate-search-field')),
      '우육',
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('translate-history-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('translate-history-b')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('translate-search-field')),
      '짜장',
    );
    await tester.pump();
    expect(find.text('찾는 번역이 없어요'), findsOneWidget);
  });
}
