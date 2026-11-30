import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/presentation/chat/widget/chat_failure_text.dart';

void main() {
  // 앱은 main 에서 부른다.
  setUpAll(() => initializeDateFormatting('ko'));

  test('크레딧 부족 · 모델 없음 문구(ko)', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ko'));

    expect(
      chatFailureText(l10n, ChatFailure.quotaExceeded),
      '크레딧이나 사용 한도가 다 됐어요. 결제 · 한도 설정을 확인해 주세요',
    );
    expect(
      chatFailureText(l10n, ChatFailure.modelUnavailable),
      '지금 모델을 쓸 수 없어요. 잠시 뒤 다시 물어봐 주세요',
    );
  });

  test('모델 목록 없음 · 모델 바꿈 문구(ko)', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ko'));

    expect(
      chatFailureText(l10n, ChatFailure.noModels),
      '모델 목록을 받지 못했어요. 연결을 확인해 주세요',
    );
    expect(
      chatFailureText(l10n, ChatFailure.modelReplaced),
      '모델을 바꿨어요. 다시 물어봐 주세요',
    );
  });

  test('모든 실패에 빈 문구가 없다', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ko'));
    for (final failure in ChatFailure.values) {
      expect(chatFailureText(l10n, failure), isNotEmpty, reason: '$failure');
    }
  });

  group('월 사용 한도', () {
    const message =
        'You have reached your specified API usage limits. You will regain '
        'access on 2026-12-01 at 00:00 UTC.';

    test('메시지에 날짜가 있으면 다시 쓸 수 있는 때를 문구에 넣는다', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('ko'));
      const detail = ChatErrorDetail(
        stage: ChatErrorStage.http,
        httpStatus: 400,
        type: 'invalid_request_error',
        message: message,
      );
      final when = DateFormat.MMMd(
        'ko',
      ).add_jm().format(DateTime.utc(2026, 12, 1).toLocal());

      expect(
        chatFailureText(l10n, ChatFailure.spendLimitReached, detail: detail),
        '이번 달 API 사용 한도에 닿았어요. Anthropic 콘솔의 Limits 에서 한도를 올리거나 '
        '$when 뒤에 다시 써 주세요',
      );
    });

    test('날짜가 없으면 한도 올리기 안내만', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('ko'));

      expect(
        chatFailureText(l10n, ChatFailure.spendLimitReached),
        '이번 달 API 사용 한도에 닿았어요. Anthropic 콘솔의 Limits 에서 한도를 올려 주세요',
      );
    });
  });

  testWidgets('ChatFailureDetail 은 진단 한 줄을 작고 흐리게 보인다', (tester) async {
    const detail = ChatErrorDetail(
      stage: ChatErrorStage.http,
      httpStatus: 400,
      type: 'invalid_request_error',
      message: 'bad',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: ChatFailureDetail(detail)),
      ),
    );

    final text = tester.widget<Text>(
      find.text('HTTP 400 · invalid_request_error · bad'),
    );
    final theme = Theme.of(tester.element(find.byType(ChatFailureDetail)));
    expect(text.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
    expect(text.style?.color, theme.colorScheme.onSurfaceVariant);
  });
}
