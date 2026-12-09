import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/diary/ai_fill/diary_form_tools.dart';
import 'package:walk/presentation/ai_fill/ai_fill_openers.dart';
import 'package:walk/presentation/diary/ai_fill/diary_fill_opener.dart';

/// 열고 올리면 true 는 작성 화면 테스트(`entry_editor_page_test` 'AI로 채우기 — 물어보기 칩으로 열기')가 본다.
void main() {
  const opener = DiaryFillOpener();

  test('등록돼 있고 일기 초안만 받는다', () {
    const draft = DiaryFillDraft(body: '글');

    expect(aiFillOpenerOf(draft), isA<DiaryFillOpener>());
    expect(opener.formName, DiaryFormTools.toolName);
  });

  test('첫 줄 미리보기 — 첫 줄만, 길면 자르고 …', () {
    expect(DiaryFillOpener.preview('  바다를 봤다.\n둘째 줄'), '바다를 봤다.');
    expect(
      DiaryFillOpener.preview('가' * 25),
      '${'가' * DiaryFillOpener.previewMax}…',
    );
  });

  testWidgets('칩 라벨 — 열기 · 올림', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      ),
    );
    const draft = DiaryFillDraft(body: '바다를 봤다.');
    final now = DateTime(2026, 11, 25);

    expect(
      opener.chipLabel(ctx, draft, now, saved: false),
      '일기 쓰기 열기 — 바다를 봤다.',
    );
    expect(opener.chipLabel(ctx, draft, now, saved: true), '올림 — 바다를 봤다.');
  });
}
