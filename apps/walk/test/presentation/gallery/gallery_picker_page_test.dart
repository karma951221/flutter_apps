import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/diary/entity/entry_media.dart';
import 'package:walk/domain/gallery/gallery_library.dart';
import 'package:walk/presentation/diary/media_picker.dart';
import 'package:walk/presentation/gallery/gallery_picker_page.dart';
import 'package:walk/presentation/lock/media_pick_guard.dart';

import '../../support/fake_gallery.dart';

void main() {
  late FakeGallery gallery;
  late List<List<PickedMedia>> results;
  late int systemPicks;

  setUp(() {
    gallery = FakeGallery();
    results = [];
    systemPicks = 0;
    getIt
      ..registerSingleton<GalleryLibrary>(gallery)
      ..registerSingleton<MediaPickGuard>(MediaPickGuard());
  });
  tearDown(getIt.reset);

  Future<void> open(WidgetTester tester, {int limit = 3}) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => results.add(
                await pickFromGallery(
                  context,
                  limit: limit,
                  system: () async {
                    systemPicks++;
                    return [(path: '/sys', kind: MediaKind.photo)];
                  },
                ),
              ),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  Finder tile(String id) => find.byKey(ValueKey('gallery-$id'));

  testWidgets('크게 보기 아래 3칸 정사각 격자, 영상은 길이를 단다', (tester) async {
    await open(tester);

    final preview = tester.getSize(find.byKey(const Key('gallery-preview')));
    expect(preview.width, 400);
    final size = tester.getSize(tile('v'));
    expect(size.width, closeTo(400 / 3, 2));
    expect(size.height, closeTo(size.width, 0.5));
    expect(
      find.descendant(of: tile('v'), matching: find.text('1:15')),
      findsOneWidget,
    );
  });

  testWidgets('여러 장 고르면 번호가 붙고, 완료하면 그 순서로 돌려준다', (tester) async {
    await open(tester);
    await tester.tap(tile('p1'));
    await tester.tap(tile('v'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: tile('p1'), matching: find.text('1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile('v'), matching: find.text('2')),
      findsOneWidget,
    );

    await tester.tap(find.text('완료 2'));
    await tester.pumpAndSettle();
    expect(results.single, [
      (path: '/cache/p1', kind: MediaKind.photo),
      (path: '/cache/v', kind: MediaKind.video),
    ]);
  });

  testWidgets('한도를 넘으면 알린다', (tester) async {
    await open(tester, limit: 2);
    for (final id in ['v', 'p0', 'p1']) {
      await tester.tap(tile(id));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('2개까지 고를 수 있어요'), findsOneWidget);
  });

  testWidgets('한 장만 고르면 번호 대신 체크, 고르기 전에는 완료를 누를 수 없다', (tester) async {
    await open(tester, limit: 1);
    await tester.tap(find.text('완료'));
    await tester.pumpAndSettle();
    expect(results, isEmpty);

    await tester.tap(tile('p0'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: tile('p0'), matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    await tester.tap(find.text('완료'));
    await tester.pumpAndSettle();
    expect(results.single.single.path, '/cache/p0');
  });

  testWidgets('제목을 누르면 앨범을 고른다', (tester) async {
    await open(tester);
    await tester.tap(find.text('최근 항목'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
    expect(find.text('Camera'), findsOneWidget);
    expect(tile('p1000'), findsOneWidget);
  });

  testWidgets('권한이 없으면 설정 열기 · 휴대폰 앨범으로 고르기', (tester) async {
    gallery.access = GalleryAccess.denied;
    await open(tester);
    await tester.tap(find.text('설정 열기'));
    expect(gallery.settingsCalls, 1);
    await tester.tap(find.text('다른 앱으로 고르기'));
    await tester.pumpAndSettle();
    expect(systemPicks, 1);
    expect(results.single.single.path, '/sys');
  });

  testWidgets('일부 사진만 허용했으면 더 고르기 띠', (tester) async {
    gallery.access = GalleryAccess.limited;
    await open(tester);
    await tester.tap(find.text('더 허용'));
    await tester.pumpAndSettle();
    expect(gallery.manageCalls, 1);
  });

  testWidgets('닫으면 빈 목록', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();
    expect(results.single, isEmpty);
  });

  testWidgets('앨범 접근이 등록되지 않았으면 바로 시스템 고르기', (tester) async {
    await getIt.unregister<GalleryLibrary>();
    await open(tester);
    expect(systemPicks, 1);
    expect(results.single.single.path, '/sys');
  });
}
