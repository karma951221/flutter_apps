import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/chat/chat_settings.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/translate/translate_photo_store.dart';
import 'package:walk/domain/translate/translate_settings.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_repository.dart';
import 'package:walk/domain/translate/translator.dart';
import 'package:walk/presentation/translate/page/translate_page.dart';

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

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TranslatePage(active: true),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('키가 없으면 버튼 대신 키 안내', (tester) async {
    chat.key = null;
    await pump(tester);
    expect(find.text('번역하려면 물어보기에 AI 키를 연결해 주세요'), findsOneWidget);
    expect(find.byKey(const Key('translate-camera')), findsNothing);
  });

  testWidgets('키가 있으면 찍기 · 앨범 · 대상 언어, 기록이 없으면 안내', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('translate-camera')), findsOneWidget);
    expect(find.byKey(const Key('translate-gallery')), findsOneWidget);
    expect(find.text('한국어로 번역'), findsOneWidget);
    expect(find.text('메뉴판이나 안내문을 찍으면 번역하고 설명해 드려요'), findsOneWidget);
    expect(find.text('GPT 로 번역하는 것은 시험하지 않았어요'), findsNothing);
  });

  testWidgets('GPT 연결이면 미검증 안내(D3)', (tester) async {
    chat.vendor = ChatVendor.openai;
    settings.consentedVendor = null;
    await pump(tester);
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
    expect(find.text('최근 번역'), findsOneWidget);
    final b = find.byKey(const ValueKey('translate-history-b'));
    final a = find.byKey(const ValueKey('translate-history-a'));
    expect(tester.getTopLeft(b).dy, lessThan(tester.getTopLeft(a).dy));
    expect(find.text('풋콩 · 가라아게'), findsOneWidget);
    expect(find.text('번역하지 못했어요. 연결을 확인하고 다시 해 보세요'), findsOneWidget);
  });

  testWidgets('대상 언어 칩으로 바꾼다', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('translate-target')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('translate-lang-ja')));
    await tester.pumpAndSettle();
    expect(settings.target.code, 'ja');
    expect(find.text('日本語로 번역'), findsOneWidget);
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
}
