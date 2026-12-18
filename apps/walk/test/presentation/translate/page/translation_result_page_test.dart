import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/translate/translate_photo_store.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translation_repository.dart';
import 'package:walk/domain/translate/translator.dart';
import 'package:walk/presentation/translate/page/translation_result_page.dart';
import 'package:walk/presentation/chat/attachment/chat_file_picker.dart';
import 'package:walk/presentation/chat/chat_open_requests.dart';
import 'package:walk/presentation/translate/page/translation_show_page.dart';

import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_model_registry.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_chat_usage_log.dart';
import '../../../support/translate_fakes.dart';
import '../../../support/unused_chat_attachments.dart';

class _Ids implements IdGenerator {
  var _n = 0;
  @override
  String newId() => 'id${_n++}';
}

Translation _t({
  TranslationStatus status = TranslationStatus.done,
  List<TranslationLine> lines = const [],
}) => Translation(
  id: 't1',
  createdAt: DateTime(2026, 12, 18, 12),
  photoPath: '/nope/t1.jpg',
  rect: TranslateRect.full,
  targetLang: 'ko',
  model: 'claude-haiku-5-5',
  status: status,
  srcLang: 'zh-Hant',
  kind: TranslationKind.menu,
  lines: lines,
);

const _lines = <TranslationLine>[
  TranslationLine.section(orig: '麵食類', tr: '면 요리'),
  TranslationLine.item(
    orig: '牛肉麵',
    tr: '우육면',
    reading: '뉴러우몐',
    desc: '소고기 국수',
    price: '180',
  ),
  TranslationLine.text(orig: '本店不收信用卡', tr: '카드를 받지 않습니다'),
];

void main() {
  late FakeTranslationRepository repo;
  late ChatOpenRequests requests;

  setUp(() {
    repo = FakeTranslationRepository();
    requests = ChatOpenRequests();
    getIt
      ..registerSingleton<ChatOpenRequests>(requests)
      ..registerSingleton<ChatFilePicker>(const NoopChatFilePicker());
    final photos = FakeTranslatePhotoStore();
    final settings = FakeTranslateSettings()
      ..consentedVendor = ChatVendor.anthropic;
    getIt
      ..registerSingleton<TranslationRepository>(repo)
      ..registerSingleton<TranslatePhotoStore>(photos)
      ..registerSingleton<Translator>(
        Translator(
          FakeChatModelRegistry({
            ChatVendor.anthropic: ScriptedTranslateModel(const []),
          }),
          FakeChatSettings('sk-ant-test'),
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

  Future<void> pump(WidgetTester tester, Translation t) async {
    repo.put(t);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TranslationResultPage(id: 't1'),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('섹션 · 항목 · 글을 그리고 언어 · 종류 머리를 보인다', (tester) async {
    await pump(tester, _t(lines: _lines));
    expect(find.text('繁體中文 → 한국어 · 메뉴판'), findsOneWidget);
    expect(find.text('면 요리 · 麵食類'), findsOneWidget);
    expect(find.text('우육면'), findsOneWidget);
    expect(find.text('180'), findsOneWidget);
    expect(find.textContaining('뉴러우몐', findRichText: true), findsOneWidget);
    expect(find.text('소고기 국수'), findsOneWidget);
    expect(find.text('카드를 받지 않습니다'), findsOneWidget);
    expect(find.byKey(const Key('translate-show')), findsNothing);
  });

  testWidgets('항목을 고르고 수량을 늘려 직원에게 보여준다', (tester) async {
    await pump(tester, _t(lines: _lines));
    await tester.tap(find.text('우육면'));
    await tester.pump();
    expect(find.text('보여주기 (1)'), findsOneWidget);
    await tester.tap(find.byTooltip('하나 더'));
    await tester.pump();
    expect(find.text('보여주기 (2)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('translate-show')));
    await tester.pumpAndSettle();
    expect(find.byType(TranslationShowPage), findsOneWidget);
    expect(find.text('牛肉麵'), findsOneWidget);
    expect(find.text('×2'), findsOneWidget);
  });

  testWidgets('수량을 0 으로 줄이면 고르기가 풀린다', (tester) async {
    await pump(tester, _t(lines: _lines));
    await tester.tap(find.text('우육면'));
    await tester.pump();
    await tester.tap(find.byTooltip('하나 빼기'));
    await tester.pump();
    expect(find.byKey(const Key('translate-show')), findsNothing);
  });

  testWidgets('길게 누르면 원문을 복사한다', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pump(tester, _t(lines: _lines));
    await tester.longPress(find.text('우육면'));
    await tester.pump();
    expect(copied, '牛肉麵');
    expect(find.text('원문을 복사했어요'), findsOneWidget);
  });

  testWidgets('부분 완료면 경고 띠와 [다시]', (tester) async {
    await pump(tester, _t(status: TranslationStatus.partial, lines: _lines));
    expect(find.text('일부만 번역했어요'), findsOneWidget);
  });

  testWidgets('받는 중이고 아직 줄이 없으면 안내 · 멈추기', (tester) async {
    await pump(tester, _t(status: TranslationStatus.streaming));
    expect(find.text('번역하는 중…'), findsOneWidget);
    expect(find.text('멈추기'), findsOneWidget);
    // 줄이 오면 바로 그린다.
    repo.put(
      _t(status: TranslationStatus.streaming, lines: _lines.sublist(1, 2)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('우육면'), findsOneWidget);
  });

  testWidgets('글자 없음이면 사유와 [다시]', (tester) async {
    await pump(
      tester,
      _t(status: TranslationStatus.none).copyWith(note: '흐려요'),
    );
    expect(find.text('번역할 글자를 찾지 못했어요'), findsOneWidget);
    expect(find.text('흐려요'), findsOneWidget);
  });

  testWidgets('[이어서 묻기] — 번역 결과 글 파일 · 메뉴 질문 · 사진 칩으로 새 대화를 연다', (
    tester,
  ) async {
    final seeds = <ChatSeed>[];
    final tabs = <void>[];
    requests.seeds.listen(seeds.add);
    requests.tabRequests.listen(tabs.add);
    await pump(tester, _t(lines: _lines));

    await tester.tap(find.byKey(const Key('translate-follow-up')));
    await tester.pump();
    await tester.pump();
    expect(tabs, hasLength(1));
    final seed = seeds.single;
    expect(seed.files.single.name, '번역 결과.txt');
    expect(seed.files.single.path, '/staged/translate-t1/번역 결과.txt');
    expect(seed.questions, hasLength(3));
    expect(seed.offerLabel, '사진 붙이기');
    final photo = await seed.offer!();
    expect(photo?.name, 'photo.jpg');

    // 첫 답을 저장하면 번역 기록에 대화를 잇는다 → [대화 열기].
    seed.onConversation!('c7');
    await tester.pump();
    await tester.pump();
    expect((await repo.get('t1'))!.conversationId, 'c7');
    expect(
      find.byKey(const Key('translate-open-conversation')),
      findsOneWidget,
    );
  });

  testWidgets('[대화 열기] 는 그 대화를 탭 전환과 함께 연다', (tester) async {
    final opened = <String>[];
    final tabs = <void>[];
    requests.requests.listen(opened.add);
    requests.tabRequests.listen(tabs.add);
    await pump(tester, _t(lines: _lines).copyWith(conversationId: 'c7'));
    await tester.tap(find.byKey(const Key('translate-open-conversation')));
    await tester.pump();
    expect(opened, ['c7']);
    expect(tabs, hasLength(1));
  });

  testWidgets('받는 중 · 줄이 없으면 [이어서 묻기] 가 없다', (tester) async {
    await pump(tester, _t(status: TranslationStatus.streaming, lines: _lines));
    expect(find.byKey(const Key('translate-follow-up')), findsNothing);
  });
}
