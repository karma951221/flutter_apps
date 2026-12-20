import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/chat/persona/answer_feedback.dart';
import 'package:walk/presentation/chat/widget/answer_feedback_bar.dart';
import 'package:walk/presentation/chat/widget/dislike_reason_sheet.dart';

Widget _app(Widget home) => MaterialApp(
  theme: AppTheme.light(),
  locale: const Locale('ko'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: home),
);

void main() {
  testWidgets('좋아요 · 싫어요 바는 누른 쪽을 알리고 고른 쪽만 선택 표시한다', (tester) async {
    final pressed = <AnswerRating>[];
    await tester.pumpWidget(
      _app(AnswerFeedbackBar(rating: AnswerRating.up, onRate: pressed.add)),
    );

    final up = tester.widget<IconButton>(
      find.byKey(const Key('chat-feedback-up')),
    );
    final down = tester.widget<IconButton>(
      find.byKey(const Key('chat-feedback-down')),
    );
    expect(up.isSelected, isTrue);
    expect(down.isSelected, isFalse);

    await tester.tap(find.byKey(const Key('chat-feedback-down')));
    expect(pressed, [AnswerRating.down]);
  });

  testWidgets('이유 시트는 고른 이유와 메모를 돌려주고, 그냥 닫으면 null', (tester) async {
    final results = <DislikeReasons?>[];
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                results.add(await showDislikeReasonSheet(context)),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chat-dislike-tooLong')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-dislike-generic')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-dislike-generic')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('chat-dislike-note')), '표로');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chat-dislike-send')));
    await tester.pumpAndSettle();

    expect(results.single?.reasons, [AnswerDislikeReason.tooLong]);
    expect(results.single?.note, '표로');

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(results, hasLength(2));
    expect(results.last, isNull);
  });
}
