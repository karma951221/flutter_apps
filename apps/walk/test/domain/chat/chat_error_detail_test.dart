import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';

void main() {
  const usageLimit =
      'You have reached your specified API usage limits. You will regain '
      'access on 2026-12-01 at 00:00 UTC.';

  group('sanitizeChatErrorMessage', () {
    test('300자를 넘으면 자르고 … 를 붙인다', () {
      final out = sanitizeChatErrorMessage('a' * 301)!;
      expect(out.length, chatErrorMessageLimit + 1);
      expect(out, '${'a' * chatErrorMessageLimit}…');
      expect(sanitizeChatErrorMessage('a' * 300), 'a' * 300);
    });

    test('Anthropic · OpenAI 키처럼 보이는 것을 가린다', () {
      expect(
        sanitizeChatErrorMessage('x sk-ant-api03-AAAAbbbb_cc-DD y'),
        'x sk-••• y',
      );
      expect(
        sanitizeChatErrorMessage(
          'Incorrect API key provided: sk-proj-abc123XYZ.',
        ),
        'Incorrect API key provided: sk-•••.',
      );
      expect(sanitizeChatErrorMessage('sk-ant-secret'), 'sk-•••');
    });

    test('가린 뒤에 자른다 — 잘린 키 꼬리가 남지 않는다', () {
      final out = sanitizeChatErrorMessage(
        '${'a' * 290} sk-ant-api03-${'K' * 40}',
      )!;
      expect(out, isNot(contains('KKK')));
    });

    test('공백 · 줄바꿈을 접고, 비면 null', () {
      expect(sanitizeChatErrorMessage('  a\n\n b  '), 'a b');
      expect(sanitizeChatErrorMessage('   '), isNull);
      expect(sanitizeChatErrorMessage(null), isNull);
    });
  });

  group('ChatErrorDetail.summary', () {
    test('HTTP 상태 · type · code · message', () {
      expect(
        const ChatErrorDetail(
          stage: ChatErrorStage.http,
          httpStatus: 400,
          type: 'invalid_request_error',
          message: 'm',
        ).summary,
        'HTTP 400 · invalid_request_error · m',
      );
    });

    test('code 가 type 과 같으면 한 번만', () {
      expect(
        const ChatErrorDetail(
          stage: ChatErrorStage.http,
          httpStatus: 429,
          type: 'insufficient_quota',
          code: 'insufficient_quota',
        ).summary,
        'HTTP 429 · insufficient_quota',
      );
    });

    test('HTTP 가 아니면 단계 이름', () {
      expect(
        const ChatErrorDetail(
          stage: ChatErrorStage.empty,
          message: 'stop: endTurn',
        ).summary,
        'empty · stop: endTurn',
      );
      expect(
        const ChatErrorDetail(stage: ChatErrorStage.parse).summary,
        'parse',
      );
    });
  });

  group('월 사용 한도', () {
    test('실제 메시지를 알아보고 다시 쓸 수 있는 때를 읽는다', () {
      expect(isUsageLimitMessage(usageLimit), isTrue);
      expect(usageLimitResumesAt(usageLimit), DateTime.utc(2026, 12, 1));
      expect(
        usageLimitResumesAt(
          'You have reached your specified API usage limits. '
          'You will regain access on 2027-01-01 at 09:30 UTC.',
        ),
        DateTime.utc(2027, 1, 1, 9, 30),
      );
    });

    test('날짜가 없거나 이상하면 null, 다른 메시지는 한도가 아니다', () {
      expect(
        usageLimitResumesAt(
          'You have reached your specified API usage limits.',
        ),
        isNull,
      );
      expect(
        usageLimitResumesAt('usage limits; regain access on 2026-13-40'),
        isNull,
      );
      expect(isUsageLimitMessage('max_tokens: too large'), isFalse);
      expect(isUsageLimitMessage(null), isFalse);
      expect(usageLimitResumesAt('regain access on 2026-12-01'), isNull);
    });
  });

  group('chatFailureOf', () {
    test('quotaExceeded + 사용 한도 진단 → spendLimitReached', () {
      final detail = chatErrorDetailOf(
        ChatErrorStage.http,
        httpStatus: 400,
        type: 'invalid_request_error',
        message: usageLimit,
      );
      expect(
        chatFailureOf(ChatModelErrorKind.quotaExceeded, detail),
        ChatFailure.spendLimitReached,
      );
    });

    test('진단이 없거나 다른 quota 는 quotaExceeded 그대로', () {
      expect(
        chatFailureOf(ChatModelErrorKind.quotaExceeded),
        ChatFailure.quotaExceeded,
      );
      expect(
        chatFailureOf(
          ChatModelErrorKind.quotaExceeded,
          const ChatErrorDetail(
            stage: ChatErrorStage.http,
            httpStatus: 429,
            code: 'insufficient_quota',
            message: 'You exceeded your current quota',
          ),
        ),
        ChatFailure.quotaExceeded,
      );
    });

    test('server 는 진단이 있어도 unknown(종류는 그대로)', () {
      expect(
        chatFailureOf(
          ChatModelErrorKind.server,
          const ChatErrorDetail(stage: ChatErrorStage.http, httpStatus: 400),
        ),
        ChatFailure.unknown,
      );
    });
  });
}
