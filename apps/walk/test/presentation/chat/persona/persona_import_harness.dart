import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/persona/import/persona_importer.dart';
import 'package:walk/domain/chat/persona/persona_learner.dart';
import 'package:walk/domain/chat/repository/chat_history_repository.dart';

import '../../../support/diary_fixtures.dart' show MutableClock;
import '../../../support/fake_chat_history.dart';
import '../../../support/fake_chat_model_catalog.dart';
import '../../../support/fake_chat_model_registry.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_chat_usage_log.dart';
import '../../../support/fake_persona.dart';
import '../../../support/fake_persona_import.dart';
import '../../../support/fake_wiki_repository.dart';

class _History implements ChatHistoryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 글에서 가져오기 화면 · cubit 테스트 묶음 — 진짜 [PersonaImporter] 에 가짜 모델 · 저장소.
class PersonaImportHarness {
  final now = DateTime(2026, 12, 19, 9);
  late FakeChatSettings settings;
  late FakePersonaRepository persona;
  late FakePersonaSettings personaSettings;
  late FakePersonaSourceFetcher fetcher;
  late ScriptedChatModel model;
  late PersonaImporter importer;
  late MutableClock clock;

  Future<void> setUp() async {
    settings = FakeChatSettings('sk-ant-test')
      ..consentedVendor = ChatVendor.anthropic;
    final catalog = FakeChatModelCatalog();
    await catalog.replace(ChatVendor.anthropic, [
      ModelInfo(id: 'claude-haiku-9-5', displayName: 'h'),
    ], now);
    persona = FakePersonaRepository();
    personaSettings = FakePersonaSettings();
    fetcher = FakePersonaSourceFetcher();
    model = ScriptedChatModel();
    clock = MutableClock(now);
    final registry = FakeChatModelRegistry({ChatVendor.anthropic: model});
    final usage = FakeChatUsageLog();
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
  }
}
