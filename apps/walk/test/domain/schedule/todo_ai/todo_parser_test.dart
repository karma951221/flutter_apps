import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_connection.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/schedule/entity/todo_item.dart';
import 'package:walk/domain/schedule/todo_ai/todo_parser.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_model_registry.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_chat_usage_log.dart';
import '../../../support/schedule_fakes.dart' show FakeSchedulePreferences;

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

List<Object> _answer(String text, {StopKind stop = StopKind.endTurn}) => [
  ModelEvent.completed(
    message: AssistantMessage(parts: [AssistantPart.text(text)]),
    stop: stop,
    usage: const TokenUsage(inputTokens: 200, outputTokens: 40),
  ),
];

const _ok =
    '{"items": [{"title": "보고서 쓰기", "due": "2026-12-07"}, {"title": "우유 사기"}]}';

void main() {
  late FakeChatSettings settings;
  late FakeSchedulePreferences prefs;
  late FakeChatUsageLog usage;

  setUp(() {
    settings = FakeChatSettings('sk-ant-test-key')
      ..consentedVendor = ChatVendor.anthropic;
    prefs = FakeSchedulePreferences();
    usage = FakeChatUsageLog();
  });

  TodoParser parserOf(ChatModel model) => TodoParser(
    FakeChatModelRegistry({ChatVendor.anthropic: model}),
    settings,
    FakeChatModelCatalog(),
    prefs,
    usage,
    _Ids(),
    MutableClock(DateTime(2026, 12, 6, 9)),
  );

  group('availability', () {
    test('키가 없으면 unavailable', () async {
      settings.key = null;
      expect(
        await parserOf(_FakeModel([])).availability(),
        const TodoAiAvailability.unavailable(),
      );
    });

    test('설정에서 껐으면 unavailable', () async {
      prefs.todoAiEnabled = false;
      expect(
        await parserOf(_FakeModel([])).availability(),
        const TodoAiAvailability.unavailable(),
      );
    });

    test('동의가 없으면 needsConsent, 동의하면 ready', () async {
      settings.consentedVendor = null;
      final parser = parserOf(_FakeModel([]));
      expect(
        await parser.availability(),
        const TodoAiAvailability.needsConsent(ChatVendor.anthropic),
      );
      await parser.consent(ChatVendor.anthropic);
      expect(
        await parser.availability(),
        const TodoAiAvailability.ready(ChatVendor.anthropic),
      );
    });

    test('거절하면 설정을 끈다', () async {
      await parserOf(_FakeModel([])).decline();
      expect(prefs.todoAiEnabled, isFalse);
    });

    test('키 저장소가 던지면 unavailable', () async {
      settings.failWith = StateError('keystore');
      expect(
        await parserOf(_FakeModel([])).availability(),
        const TodoAiAvailability.unavailable(),
      );
    });
  });

  group('parse', () {
    test('성공 — 항목과 사용량(todoParse), 도구 · 생각 없이 한 번', () async {
      final model = _FakeModel(_answer(_ok));
      final result = await parserOf(model).parse('내일까지 보고서, 우유');

      expect(
        result,
        TodoParseResult.items([
          TodoDraft(title: '보고서 쓰기', due: DateTime(2026, 12, 7)),
          const TodoDraft(title: '우유 사기'),
        ]),
      );
      final request = model.requests.single;
      expect(request.tools, isEmpty);
      expect(request.thinking, isFalse);
      expect(request.maxOutputTokens, TodoParser.maxOutputTokens);
      await pumpEventQueue();
      expect(usage.records.single.purpose, ChatUsagePurpose.todoParse);
    });

    test('준비가 안 됐으면 부르지 않고 failed', () async {
      settings.consentedVendor = null;
      final model = _FakeModel(_answer(_ok));
      expect(await parserOf(model).parse('우유'), const TodoParseResult.failed());
      expect(model.requests, isEmpty);
    });

    test('빈 글이면 failed', () async {
      expect(
        await parserOf(_FakeModel(_answer(_ok))).parse('   '),
        const TodoParseResult.failed(),
      );
    });

    for (final (name, items) in [
      (
        '네트워크 오류',
        <Object>[const ChatModelException(ChatModelErrorKind.network)],
      ),
      ('거절', _answer(_ok, stop: StopKind.refusal)),
      ('형식 오류', _answer('모르겠어요')),
      ('빈 결과', _answer('{"items": []}')),
      ('완료 없음', <Object>[]),
    ]) {
      test('$name 이면 failed', () async {
        expect(
          await parserOf(_FakeModel(items)).parse('우유'),
          const TodoParseResult.failed(),
        );
      });
    }

    test('시간을 넘기면 failed', () async {
      final parser = parserOf(_FakeModel([], hang: true))
        ..timeout = const Duration(milliseconds: 10);
      expect(await parser.parse('우유'), const TodoParseResult.failed());
    });

    test('잘못된 키면 failed, 키 상태를 invalid 로', () async {
      final result = await parserOf(
        _FakeModel([const ChatModelException(ChatModelErrorKind.invalidKey)]),
      ).parse('우유');
      await pumpEventQueue();
      expect(result, const TodoParseResult.failed());
      expect(settings.status, ChatKeyStatus.invalid);
    });
  });
}
