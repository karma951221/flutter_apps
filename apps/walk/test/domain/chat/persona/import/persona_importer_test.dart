import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_connection.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/persona/import/persona_import_prompt.dart';
import 'package:walk/domain/chat/persona/import/persona_importer.dart';
import 'package:walk/domain/chat/persona/import/persona_source.dart';
import 'package:walk/domain/chat/persona/persona_learner.dart';
import 'package:walk/domain/chat/persona/persona_trait.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';

import '../../../../support/diary_fixtures.dart' show MutableClock;
import '../../../../support/fake_chat_history.dart';
import '../../../../support/fake_chat_model_catalog.dart';
import '../../../../support/fake_chat_model_registry.dart';
import '../../../../support/fake_chat_settings.dart';
import '../../../../support/fake_chat_usage_log.dart';
import '../../../../support/fake_persona.dart';
import '../../../../support/fake_persona_import.dart';
import '../../../../support/fake_wiki_repository.dart';

class _History implements ChatHistoryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PersonaTrait _trait(
  int id,
  String text, {
  int strength = 1,
  PersonaCategory category = PersonaCategory.taste,
}) => PersonaTrait(
  id: id,
  category: category,
  text: text,
  strength: strength,
  evidenceCount: 1,
  createdAt: DateTime(2026, 12, 1),
  lastSeenAt: DateTime(2026, 12, 1),
);

const _docs = [SourceDoc(title: '산', text: '주말마다 산에 간다.')];

void main() {
  final now = DateTime(2026, 12, 19, 9);
  late FakeChatSettings settings;
  late FakeChatModelCatalog catalog;
  late FakeChatUsageLog usage;
  late FakePersonaRepository persona;
  late FakePersonaSettings personaSettings;
  late ScriptedChatModel model;
  late PersonaImporter importer;

  setUp(() async {
    settings = FakeChatSettings('sk-ant-test')
      ..consentedVendor = ChatVendor.anthropic;
    catalog = FakeChatModelCatalog();
    await catalog.replace(ChatVendor.anthropic, [
      ModelInfo(id: 'claude-sonnet-9-9', displayName: 's'),
      ModelInfo(id: 'claude-haiku-9-5', displayName: 'h'),
    ], now);
    usage = FakeChatUsageLog();
    persona = FakePersonaRepository();
    personaSettings = FakePersonaSettings();
    model = ScriptedChatModel();
    final registry = FakeChatModelRegistry({ChatVendor.anthropic: model});
    final clock = MutableClock(now);
    final learner = PersonaLearner(
      registry,
      settings,
      catalog,
      _History(),
      FakeChatHistorySettings(),
      FakeWikiRepository(),
      FakePersonaSourceStore(),
      persona,
      personaSettings,
      usage,
      FixedIds(),
      clock,
    );
    importer = PersonaImporter(
      registry,
      settings,
      catalog,
      persona,
      personaSettings,
      learner,
      usage,
      FixedIds(),
      clock,
    );
  });

  void reply(List<Map<String, Object?>> traits) =>
      model.replies.add(scriptedReply(jsonEncode({'traits': traits})));

  group('suggest', () {
    test('키 · 동의가 없으면 부르지 않는다', () async {
      settings.consentedVendor = null;
      expect(await importer.ready(), isFalse);
      expect(
        await importer.suggest(_docs),
        const PersonaSuggestResult.notReady(),
      );
      expect(model.requests, isEmpty);
    });

    test(
      '초안 모델 · 도구 없음 · 사용량 personaImport, 지운 글은 빼고 같은 글엔 existingId',
      () async {
        persona.stored.add(_trait(7, '등산을 좋아한다'));
        personaSettings.forgotten = [personaTextKey('라면을 좋아한다')];
        reply([
          {'category': 'taste', 'text': '등산을 좋아한다', 'evidence': '산 글'},
          {'category': 'taste', 'text': '라면을 좋아한다'},
          {'category': 'decision', 'text': '가까운 곳을 먼저 고른다'},
        ]);

        final result = await importer.suggest(_docs);

        final request = model.requests.single;
        expect(request.model, 'claude-haiku-9-5');
        expect(request.tools, isEmpty);
        expect(request.thinking, isFalse);
        expect(request.maxOutputTokens, PersonaImportPrompt.maxOutputTokens);
        expect(request.system, contains('글이 하나다'));
        final candidates = (result as PersonaSuggestCandidates).candidates;
        expect(candidates.map((c) => c.text), ['등산을 좋아한다', '가까운 곳을 먼저 고른다']);
        expect(candidates.first.existingId, 7);
        expect(candidates.last.existingId, isNull);
        await pumpEventQueue();
        expect(usage.records.single.purpose, ChatUsagePurpose.personaImport);
      },
    );

    test('키 거절이면 invalidKey 와 키 표시, 그 밖 실패 · 못 읽음은 failed', () async {
      model.replies.add([
        const ChatModelException(ChatModelErrorKind.invalidKey),
      ]);
      expect(
        await importer.suggest(_docs),
        const PersonaSuggestResult.invalidKey(),
      );
      await pumpEventQueue();
      expect(settings.statusWrites, [ChatKeyStatus.invalid]);

      model.replies.add([const ChatModelException(ChatModelErrorKind.network)]);
      expect(
        await importer.suggest(_docs),
        const PersonaSuggestResult.failed(),
      );

      model.replies.add(scriptedReply('몰라요'));
      expect(
        await importer.suggest(_docs),
        const PersonaSuggestResult.failed(),
      );

      model.replies.add(scriptedReply('{"traits":[]}', stop: StopKind.refusal));
      expect(
        await importer.suggest(_docs),
        const PersonaSuggestResult.failed(),
      );
    });
  });

  group('save', () {
    test('새 것은 강도 2, 같은 글은 강도 max(지금, 2) · 마지막 확인만 새로', () async {
      persona.stored
        ..add(_trait(1, '등산을 좋아한다', strength: 1))
        ..add(_trait(2, '커피를 좋아한다', strength: 4));

      final saved = await importer.save(const [
        PersonaCandidate(
          category: PersonaCategory.taste,
          text: '등산을 좋아한다',
          existingId: 1,
        ),
        PersonaCandidate(
          category: PersonaCategory.taste,
          text: '커피를 좋아한다',
          existingId: 2,
        ),
        PersonaCandidate(
          category: PersonaCategory.decision,
          text: '가까운 곳을 고른다',
        ),
      ]);

      expect(saved, (added: 1, refreshed: 2, skipped: 0));
      expect(persona.byId(1)!.strength, 2);
      expect(persona.byId(1)!.lastSeenAt, now);
      expect(persona.byId(1)!.evidenceCount, 1);
      expect(persona.byId(2)!.strength, 4);
      final added = persona.stored.firstWhere((t) => t.text == '가까운 곳을 고른다');
      expect(added.strength, personaPromptThreshold);
      expect(added.category, PersonaCategory.decision);
    });

    test('빈 자리만큼만 넣고 기존 항목은 밀어내지 않는다 · 지운 글은 넣지 않는다', () async {
      for (var i = 1; i < maxPersonaTraits; i++) {
        persona.stored.add(_trait(i, '성향 $i'));
      }
      personaSettings.forgotten = [personaTextKey('지운 성향')];
      expect(await importer.freeSlots(), 1);

      final saved = await importer.save(const [
        PersonaCandidate(category: PersonaCategory.taste, text: '지운 성향'),
        PersonaCandidate(category: PersonaCategory.taste, text: '새 성향 하나'),
        PersonaCandidate(category: PersonaCategory.taste, text: '새 성향 둘'),
      ]);

      expect(saved, (added: 1, refreshed: 0, skipped: 1));
      expect(persona.stored, hasLength(maxPersonaTraits));
      expect(persona.stored.any((t) => t.text == '성향 1'), isTrue);
      expect(persona.stored.any((t) => t.text == '지운 성향'), isFalse);
    });
  });
}
