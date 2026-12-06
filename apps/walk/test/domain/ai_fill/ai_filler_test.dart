import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/ai_fill/ai_fill_prompt.dart';
import 'package:walk/domain/ai_fill/ai_filler.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';

import '../../support/ai_fill_fakes.dart';
import '../../support/diary_fixtures.dart' show MutableClock;
import '../../support/fake_chat_model_catalog.dart';
import '../../support/fake_chat_model_registry.dart';
import '../../support/fake_chat_settings.dart';
import '../../support/fake_chat_usage_log.dart';

class _Ids implements IdGenerator {
  @override
  String newId() => 'q1';
}

class _FakeModel implements ChatModel {
  _FakeModel(this.items, {this.hang = false});

  final List<Object> items;
  final bool hang;
  final requests = <ModelRequest>[];

  @override
  bool get progressNotes => false;

  @override
  ChatVendor get vendor => ChatVendor.anthropic;

  @override
  Future<ModelListResult> listModels(String apiKey) async =>
      const ModelListResult.ok([]);

  @override
  Stream<ModelEvent> stream(ModelRequest request) async* {
    requests.add(request);
    if (hang) await Completer<void>().future;
    for (final item in items) {
      if (item is ModelEvent) {
        yield item;
      } else {
        throw item;
      }
    }
  }
}

List<Object> _completed(List<AssistantPart> parts) => [
  ModelEvent.completed(
    message: AssistantMessage(parts: parts),
    stop: StopKind.toolUse,
    usage: const TokenUsage(inputTokens: 120, outputTokens: 30),
  ),
];

List<Object> _call(Map<String, Object?> input, {String? name}) => _completed([
  AssistantPart.toolCall(
    id: 'c1',
    name: name ?? NoteForm.toolName,
    input: input,
  ),
]);

void main() {
  const form = NoteForm();
  late FakeChatSettings settings;
  late FakeAiFillSettings fillSettings;
  late FakeChatUsageLog usage;

  setUp(() {
    settings = FakeChatSettings('sk-ant-test-key')
      ..consentedVendor = ChatVendor.anthropic;
    fillSettings = FakeAiFillSettings();
    usage = FakeChatUsageLog();
  });

  AiFiller fillerOf(ChatModel model) => AiFiller(
    FakeChatModelRegistry({ChatVendor.anthropic: model}),
    settings,
    FakeChatModelCatalog(),
    fillSettings,
    usage,
    _Ids(),
    MutableClock(DateTime(2026, 12, 6, 9)),
  );

  group('availability', () {
    test('키가 없으면 unavailable', () async {
      settings.key = null;
      expect(
        await fillerOf(_FakeModel([])).availability(),
        const AiFillAvailability.unavailable(),
      );
    });

    test('껐으면 unavailable', () async {
      fillSettings.enabled = false;
      expect(
        await fillerOf(_FakeModel([])).availability(),
        const AiFillAvailability.unavailable(),
      );
    });

    test('물어보기 동의가 있으면 따로 묻지 않는다', () async {
      expect(
        await fillerOf(_FakeModel([])).availability(),
        const AiFillAvailability.ready(ChatVendor.anthropic),
      );
    });

    test('동의가 없으면 needsConsent → 동의하면 ready, 거절하면 끈다', () async {
      settings.consentedVendor = null;
      final filler = fillerOf(_FakeModel([]));
      expect(
        await filler.availability(),
        const AiFillAvailability.needsConsent(ChatVendor.anthropic),
      );
      await filler.consent(ChatVendor.anthropic);
      expect(
        await filler.availability(),
        const AiFillAvailability.ready(ChatVendor.anthropic),
      );
      await filler.decline();
      expect(fillSettings.enabled, isFalse);
    });
  });

  group('fill', () {
    test('도구 하나 · 생각 끔 · 적은 글과 오늘만 보내고, 같은 검증으로 초안', () async {
      final model = _FakeModel(_call({'text': '우유 사기'}));
      final result = await fillerOf(model).fill(form, '우유 사기 메모');
      expect(result, const AiFillResult<NoteDraft>.filled(NoteDraft('우유 사기')));
      final request = model.requests.single;
      expect([for (final t in request.tools) t.name], [NoteForm.toolName]);
      expect(request.thinking, isFalse);
      expect(request.system, contains(form.chatRule));
      expect(request.messages, hasLength(1));
      expect(
        request.messages.single,
        ChatMessage.user(
          AiFillPrompt.user('우유 사기 메모', DateTime(2026, 12, 6, 9)),
        ),
      );
      expect(usage.records.single.purpose, ChatUsagePurpose.aiFill);
    });

    test('도구를 부르지 않으면 failed(사용량은 남긴다)', () async {
      final model = _FakeModel(_completed([const AssistantPart.text('채웠어요')]));
      expect(
        await fillerOf(model).fill(form, '우유'),
        const AiFillResult<NoteDraft>.failed(),
      );
      expect(usage.records, hasLength(1));
    });

    test('다른 도구 · 검증 거절이면 failed', () async {
      expect(
        await fillerOf(
          _FakeModel(_call({'text': 'x'}, name: 'fill_x_form')),
        ).fill(form, '우유'),
        const AiFillResult<NoteDraft>.failed(),
      );
      expect(
        await fillerOf(_FakeModel(_call({'text': ''}))).fill(form, '우유'),
        const AiFillResult<NoteDraft>.failed(),
      );
    });

    test('네트워크 오류 · 동의 없음 · 빈 글이면 failed, 보내지 않는다', () async {
      expect(
        await fillerOf(
          _FakeModel([const ChatModelException(ChatModelErrorKind.network)]),
        ).fill(form, '우유'),
        const AiFillResult<NoteDraft>.failed(),
      );
      settings.consentedVendor = null;
      final model = _FakeModel(_call({'text': '우유'}));
      expect(
        await fillerOf(model).fill(form, '우유'),
        const AiFillResult<NoteDraft>.failed(),
      );
      expect(model.requests, isEmpty);
      settings.consentedVendor = ChatVendor.anthropic;
      expect(
        await fillerOf(model).fill(form, '  '),
        const AiFillResult<NoteDraft>.failed(),
      );
      expect(model.requests, isEmpty);
    });

    test('시간 초과면 failed', () async {
      final filler = fillerOf(_FakeModel(const [], hang: true))
        ..timeout = const Duration(milliseconds: 10);
      expect(
        await filler.fill(form, '우유'),
        const AiFillResult<NoteDraft>.failed(),
      );
    });
  });

  test('보내는 글은 길이를 자르고 오늘 날짜 · 요일을 싣는다', () {
    final text = AiFillPrompt.user(
      '가' * (AiFillPrompt.maxInputLength + 50),
      DateTime(2026, 12, 6, 9),
    );
    expect(text, contains('2026-12-06 (일)'));
    expect(text, isNot(contains('가' * (AiFillPrompt.maxInputLength + 1))));
  });
}
