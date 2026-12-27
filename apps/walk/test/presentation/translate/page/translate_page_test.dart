import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/chat/chat_settings.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/translate/translate_language.dart';
import 'package:walk/domain/translate/translate_photo_store.dart';
import 'package:walk/domain/translate/translate_settings.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_repository.dart';
import 'package:walk/domain/translate/translator.dart';
import 'package:walk/presentation/translate/page/translate_page.dart';
import 'package:walk/presentation/translate/widget/translate_add_sheet.dart';

import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_model_registry.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_chat_usage_log.dart';
import '../../../support/translate_fakes.dart';

class _Ids implements IdGenerator {
  var _n = 0;
  @override
  String newId() => 'id${_n++}';
}

void main() {
  late FakeTranslationRepository repo;
  late FakeChatSettings chat;
  late FakeTranslateSettings settings;

  setUp(() {
    repo = FakeTranslationRepository();
    chat = FakeChatSettings('sk-ant-test');
    settings = FakeTranslateSettings();
    final photos = FakeTranslatePhotoStore();
    getIt
      ..registerSingleton<TranslationRepository>(repo)
      ..registerSingleton<TranslatePhotoStore>(photos)
      ..registerSingleton<TranslateSettings>(settings)
      ..registerSingleton<ChatSettings>(chat)
      ..registerSingleton<Translator>(
        Translator(
          FakeChatModelRegistry({
            ChatVendor.anthropic: ScriptedTranslateModel(const []),
          }),
          chat,
          FakeChatModelCatalog(),
          settings,
          repo,
          photos,
          FakeChatUsageLog(),
          _Ids(),
          const Clock(),
        ),
      );
  });

  tearDown(() => getIt.reset());

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(400, 1600),
    Locale locale = const Locale('ko'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: TranslatePage(active: true),
          floatingActionButton: TranslateNewButton(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> openAdd(WidgetTester tester) async {
    await tester.tap(find.byTooltip('새 번역'));
    await tester.pumpAndSettle();
  }

  testWidgets('키가 없으면 키 안내, ＋ 는 시트 대신 알린다', (tester) async {
    chat.key = null;
    await pump(tester);
    expect(find.text('번역하려면 물어보기에 AI 키를 연결해 주세요'), findsOneWidget);
    await openAdd(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('번역하려면 물어보기에 AI 키를 연결해 주세요'), findsNWidgets(2));
  });

  testWidgets('기록이 없으면 안내와 [새 번역], 시트에서 언어 · 찍기 · 앨범을 고른다', (tester) async {
    await pump(tester);
    expect(find.text('메뉴판이나 안내문을 찍으면 번역하고 설명해 드려요'), findsOneWidget);
    expect(find.byKey(const Key('translate-camera')), findsNothing);

    await tester.tap(find.text('새 번역'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('translate-camera')), findsOneWidget);
    expect(find.byKey(const Key('translate-gallery')), findsOneWidget);
    expect(find.text('자동 감지 → 한국어'), findsOneWidget);
    expect(find.text('GPT 로 번역하는 것은 시험하지 않았어요'), findsNothing);
  });

  testWidgets('GPT 연결이면 미검증 안내(D3)', (tester) async {
    chat.vendor = ChatVendor.openai;
    settings.consentedVendor = null;
    await pump(tester);
    await openAdd(tester);
    expect(find.text('GPT 로 번역하는 것은 시험하지 않았어요'), findsOneWidget);
  });

  testWidgets('기록은 최근 것부터, 첫 항목 번역 둘을 보인다', (tester) async {
    repo
      ..put(
        Translation(
          id: 'a',
          createdAt: DateTime(2026, 12, 17, 9),
          photoPath: '/nope/a.jpg',
          rect: TranslateRect.full,
          targetLang: 'ko',
          model: 'm',
          status: TranslationStatus.failed,
        ),
      )
      ..put(
        Translation(
          id: 'b',
          createdAt: DateTime(2026, 12, 18, 9),
          photoPath: '/nope/b.jpg',
          rect: TranslateRect.full,
          targetLang: 'ko',
          model: 'm',
          status: TranslationStatus.done,
          srcLang: 'ja',
          kind: TranslationKind.menu,
          lines: const [
            TranslationLine.section(orig: 'x', tr: 'y'),
            TranslationLine.item(orig: '枝豆', tr: '풋콩'),
            TranslationLine.item(orig: '唐揚げ', tr: '가라아게'),
            TranslationLine.item(orig: '刺身', tr: '회'),
          ],
        ),
      );
    await pump(tester);
    expect(find.text('2026년 12월'), findsOneWidget);
    final b = find.byKey(const ValueKey('translate-history-b'));
    final a = find.byKey(const ValueKey('translate-history-a'));
    // 두 장씩, 왼쪽이 최근.
    expect(tester.getTopLeft(b).dy, tester.getTopLeft(a).dy);
    expect(tester.getTopLeft(b).dx, lessThan(tester.getTopLeft(a).dx));
    expect(tester.getSize(b), tester.getSize(a));
    expect(find.text('풋콩 · 가라아게'), findsOneWidget);
    expect(find.text('번역하지 못했어요. 연결을 확인하고 다시 해 보세요'), findsOneWidget);
  });

  testWidgets('시트의 언어 줄로 바꾼다', (tester) async {
    await pump(tester);
    await openAdd(tester);
    await tester.tap(find.byKey(const Key('translate-target')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('translate-lang-ja')));
    await tester.pumpAndSettle();
    expect(settings.target.code, 'ja');
    expect(find.text('자동 감지 → 日本語'), findsOneWidget);
  });

  testWidgets('기록 행을 길게 눌러 지우고 [되돌리기]로 살린다', (tester) async {
    final photos = getIt<TranslatePhotoStore>() as FakeTranslatePhotoStore;
    repo.put(
      Translation(
        id: 'a',
        createdAt: DateTime(2026, 12, 18, 9),
        photoPath: '/nope/a.jpg',
        rect: TranslateRect.full,
        targetLang: 'ko',
        model: 'm',
        status: TranslationStatus.done,
        lines: const [TranslationLine.item(orig: '枝豆', tr: '풋콩')],
      ),
    );
    await pump(tester);
    expect(find.text('길게 누르면 지울 수 있어요'), findsOneWidget);

    await tester.longPress(find.byKey(const ValueKey('translate-history-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('translate-row-delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('translate-history-a')), findsNothing);
    expect(find.text('번역을 지웠어요'), findsOneWidget);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('translate-history-a')), findsOneWidget);
    // 되돌렸으니 시간이 지나도 사진을 지우지 않는다.
    await tester.pump(const Duration(seconds: 9));
    expect(photos.deleted, isEmpty);
  });

  testWidgets('지우고 그대로 두면 잠시 뒤 사진도 지운다', (tester) async {
    final photos = getIt<TranslatePhotoStore>() as FakeTranslatePhotoStore;
    repo.put(
      Translation(
        id: 'a',
        createdAt: DateTime(2026, 12, 18, 9),
        photoPath: '/nope/a.jpg',
        rect: TranslateRect.full,
        targetLang: 'ko',
        model: 'm',
        status: TranslationStatus.done,
      ),
    );
    await pump(tester);
    await tester.longPress(find.byKey(const ValueKey('translate-history-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('translate-row-delete')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 9));
    expect(photos.deleted, ['a']);
  });

  group('기록 모아 보기', () {
    Translation t(String id, String? src, String tr, {String target = 'ko'}) =>
        Translation(
          id: id,
          createdAt: DateTime(2026, 12, 18, 9),
          photoPath: '/nope/$id.jpg',
          rect: TranslateRect.full,
          targetLang: target,
          model: 'm',
          status: TranslationStatus.done,
          srcLang: src,
          lines: [
            const TranslationLine.item(orig: '前菜', tr: '전채'),
            const TranslationLine.item(orig: '飲料', tr: '음료'),
            TranslationLine.item(orig: 'x$id', tr: tr),
          ],
        );

    Finder row(String id) => find.byKey(ValueKey('translate-history-$id'));

    void seed() => repo
      ..put(t('a', 'ja', '풋콩'))
      ..put(t('b', 'ja', '우동'))
      ..put(t('c', 'zh-TW', '우육면'))
      ..put(t('d', null, '우유'));

    testWidgets('언어 조합 칩으로 거르고 [전체]로 돌아온다', (tester) async {
      seed();
      await pump(tester);
      expect(find.text('전체 4'), findsOneWidget);
      await tester.tap(find.text('日本語 → 한국어 2'));
      await tester.pump();
      expect(row('a'), findsOneWidget);
      expect(row('b'), findsOneWidget);
      expect(row('c'), findsNothing);
      expect(row('d'), findsNothing);
      await tester.tap(find.text('전체 4'));
      await tester.pump();
      expect(row('c'), findsOneWidget);
    });

    testWidgets('찾으면 맞은 줄을 보이고, 고른 조합 안에서만 찾는다', (tester) async {
      seed();
      await pump(tester);
      final field = find.byKey(const Key('translate-search-field'));
      await tester.enterText(field, '우');
      await tester.pump();
      expect(row('a'), findsNothing);
      expect(find.text('xb · 우동'), findsOneWidget);
      expect(find.text('xc · 우육면'), findsOneWidget);

      await tester.ensureVisible(find.text('繁體中文 → 한국어 1'));
      await tester.tap(find.text('繁體中文 → 한국어 1'));
      await tester.pump();
      expect(row('b'), findsNothing);
      expect(row('c'), findsOneWidget);

      await tester.enterText(field, '짜장');
      await tester.pump();
      expect(find.text('찾는 번역이 없어요'), findsOneWidget);
      await tester.tap(find.byKey(const Key('translate-search-clear')));
      await tester.pump();
      expect(row('c'), findsOneWidget);
    });

    testWidgets('고른 조합의 마지막 기록을 지우면 전체로 돌아간다', (tester) async {
      seed();
      await pump(tester);
      await tester.ensureVisible(find.text('繁體中文 → 한국어 1'));
      await tester.tap(find.text('繁體中文 → 한국어 1'));
      await tester.pump();
      await repo.delete('c');
      await tester.pump();
      await tester.pump();
      expect(row('a'), findsOneWidget);
    });

    testWidgets('달이 바뀌면 머리를 새로 단다', (tester) async {
      seed();
      repo.put(
        t('old', 'ja', '라멘').copyWith(createdAt: DateTime(2025, 11, 3)),
      );
      await pump(tester);
      expect(find.text('2026년 12월'), findsOneWidget);
      expect(
        tester.getTopLeft(row('old')).dy,
        greaterThan(tester.getTopLeft(find.text('2025년 11월')).dy),
      );
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('360dp · 글자 1.3배 · $locale 에서 넘치지 않는다', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        settings.target = TranslateLanguage.zhHans;
        seed();
        repo.put(t('e', 'ja', '아주 긴 번역 ' * 20));
        await pump(tester, size: const Size(360, 1600), locale: locale);
        expect(tester.takeException(), isNull);
        expect(row('e'), findsOneWidget);
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('translate-camera')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('조합이 하나뿐이면 칩이 없다', (tester) async {
      repo.put(t('a', 'ja', '풋콩'));
      await pump(tester);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.byKey(const Key('translate-search-field')), findsOneWidget);
    });

    testWidgets('키가 없어도 기록은 보고 찾는다', (tester) async {
      seed();
      chat.key = null;
      await pump(tester);
      expect(find.text('번역하려면 물어보기에 AI 키를 연결해 주세요'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('translate-search-field')),
        '우육',
      );
      await tester.pump();
      expect(row('c'), findsOneWidget);
    });
  });
}
