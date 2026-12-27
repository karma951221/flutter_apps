import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';
import 'package:walk/domain/ai_action/speech_restorer.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/life_review/life_ai.dart';

import '../../support/fake_chat_model_catalog.dart';
import '../../support/fake_chat_model_registry.dart';
import '../../support/fake_chat_settings.dart';
import '../../support/fake_chat_usage_log.dart';
import '../../support/gift_fakes.dart';
import '../../support/ledger_seed.dart';
import '../../support/scripted_chat_model.dart';

void main() {
  late FakeChatSettings settings;
  late FakeChatUsageLog usage;
  late TestApp gift;

  setUp(() {
    settings = FakeChatSettings('sk-ant-key')
      ..consentedVendor = ChatVendor.anthropic;
    usage = FakeChatUsageLog();
    gift = TestApp();
  });

  tearDown(() => gift.close());

  (SpeechRestorer, ScriptedChatModel) restorer(List<Object> answer) {
    final model = ScriptedChatModel([answer]);
    return (
      SpeechRestorer(
        LifeAi(
          FakeChatModelRegistry({ChatVendor.anthropic: model}),
          settings,
          FakeChatModelCatalog(),
          usage,
          const IdGenerator(Uuid()),
          const Clock(),
        ),
        settings,
        gift.ledger,
      ),
      model,
    );
  }

  String sentOf(ScriptedChatModel model) =>
      (model.requests.single.messages.single as UserMessage).text;

  test('저장한 사람 이름과 함께 도구 없이 한 번 묻고, 사용량을 남긴다', () async {
    await gift.personNamed('김민수');
    final (r, model) = restorer(scriptedText('민수한테 5만 원 줬어'));

    expect(await r.restore(' 민 수한테 오만원 줬어 '), '민수한테 5만 원 줬어');

    expect(model.requests.single.tools, isEmpty);
    expect(model.requests.single.system, SpeechRestorer.system);
    expect(
      sentOf(model),
      '<names>김민수</names>\n<speech>민 수한테 오만원 줬어</speech>',
    );
    expect(usage.records.single.purpose, ChatUsagePurpose.speechRestore);
  });

  test('일기 초안 동의만 있으면 사람 이름은 싣지 않는다', () async {
    await gift.personNamed('김민수');
    settings
      ..consentedVendor = null
      ..draftConsentedVendor = ChatVendor.anthropic;
    final (r, model) = restorer(scriptedText('내일 3시 치과'));
    expect(await r.restore('내일 새시 치가'), '내일 3시 치과');
    expect(sentOf(model), isNot(contains('김민수')));
  });

  test('답하거나 줄인 것처럼 길이가 크게 다르면 버린다', () async {
    final (long, _) = restorer(
      scriptedText('네, 내일 오후 3시에 치과 예약을 넣어 드릴게요. 다른 것도 도와드릴까요?'),
    );
    expect(await long.restore('내일 새시 치가'), isNull);
    final (short, _) = restorer(scriptedText('치과'));
    expect(
      await short.restore('내일 오후 새시에 강남역 치가 예약 좀 너어 줘 꼭 잊지 말고'),
      isNull,
    );
  });

  test('빈 글 · 키 없음 · 실패면 null', () async {
    final (r, model) = restorer(scriptedText('x'));
    expect(await r.restore('  '), isNull);
    settings.key = null;
    expect(await r.restore('내일'), isNull);
    expect(model.requests, isEmpty);

    settings.key = 'sk-ant-key';
    final (broken, _) = restorer([
      const ChatModelException(ChatModelErrorKind.network),
    ]);
    expect(await broken.restore('내일 새시'), isNull);
  });
}
