import 'dart:async';

import 'package:core/core.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk/data/translate/database/translate_database.dart';
import 'package:walk/data/translate/drift_translation_repository.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_usage_log.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/attachment/chat_attachment.dart';
import 'package:walk/domain/translate/translate_photo_store.dart';
import 'package:walk/domain/translate/translate_prompt.dart';
import 'package:walk/domain/translate/translation.dart';
import 'package:walk/domain/translate/translator.dart';

import '../../support/fake_chat_model_catalog.dart';
import '../../support/fake_chat_model_registry.dart';
import '../../support/fake_chat_settings.dart';
import '../../support/fake_chat_usage_log.dart';
import '../../support/translate_fakes.dart';

class _Ids implements IdGenerator {
  var _n = 0;
  @override
  String newId() => 'id${_n++}';
}

class _Clock extends Clock {
  @override
  DateTime now() => DateTime(2026, 12, 18, 12);
}

const _meta =
    '{"t":"meta","src":"zh-Hant","kind":"menu","title":"","cur":"TWD"}\n';
const _item1 =
    '{"t":"item","orig":"牛肉麵","read":"뉴러우몐","tr":"우육면","desc":"","price":"180"}\n';
const _item2 =
    '{"t":"item","orig":"滷肉飯","read":"루러우판","tr":"루러우판","desc":"","price":"45"}\n';
const _end = '{"t":"end","note":""}\n';

void main() {
  late TranslateDatabase db;
  late DriftTranslationRepository repo;
  late FakeChatSettings chat;
  late FakeTranslateSettings settings;
  late FakeTranslatePhotoStore photos;
  late FakeChatUsageLog usage;
  late FakeChatModelCatalog catalog;
  late _Ids ids;

  setUp(() {
    db = TranslateDatabase(NativeDatabase.memory());
    repo = DriftTranslationRepository(db);
    chat = FakeChatSettings('sk-ant-test');
    settings = FakeTranslateSettings()..consentedVendor = ChatVendor.anthropic;
    photos = FakeTranslatePhotoStore();
    usage = FakeChatUsageLog();
    catalog = FakeChatModelCatalog();
    ids = _Ids();
  });

  tearDown(() => db.close());

  Translator make(ScriptedTranslateModel model) => Translator(
    FakeChatModelRegistry({ChatVendor.anthropic: model}),
    chat,
    catalog,
    settings,
    repo,
    photos,
    usage,
    ids,
    _Clock(),
  );

  Future<Translation> finished(String id) => repo
      .watch(id)
      .firstWhere((t) => t != null && t.status != TranslationStatus.streaming)
      .then((t) => t!);

  group('availability', () {
    test('키가 없으면 noKey', () async {
      chat.key = null;
      expect(
        await make(ScriptedTranslateModel([])).availability(),
        const TranslateAvailability.noKey(),
      );
    });

    test('자체 동의가 없으면 needsConsent — 물어보기 동의와 따로', () async {
      settings.consentedVendor = null;
      final t = make(ScriptedTranslateModel([]));
      expect(
        await t.availability(),
        const TranslateAvailability.needsConsent(ChatVendor.anthropic),
      );
      await t.consent(ChatVendor.anthropic);
      expect(
        await t.availability(),
        const TranslateAvailability.ready(ChatVendor.anthropic),
      );
    });

    test('준비가 안 됐으면 start 가 아무것도 만들지 않는다', () async {
      settings.consentedVendor = null;
      final id = await make(
        ScriptedTranslateModel([]),
      ).start('/cam/a.jpg', TranslateRect.full);
      expect(id, isNull);
      expect(photos.imported, isEmpty);
      expect(await repo.watchAll().first, isEmpty);
    });
  });

  test('받으며 줄마다 저장하고 done 으로 끝낸다 · 요청 모양', () async {
    final model = ScriptedTranslateModel([
      _meta,
      _item1.substring(0, 20),
      _item1.substring(20),
      _item2,
      _end,
    ]);
    final t = make(model);
    final id = await t.start(
      '/cam/a.jpg',
      const TranslateRect(left: 0.1, top: 0.2, right: 0.9, bottom: 0.8),
    );
    final done = await finished(id!);

    expect(done.status, TranslationStatus.done);
    expect(done.srcLang, 'zh-Hant');
    expect(done.kind, TranslationKind.menu);
    expect(done.currency, 'TWD');
    expect(done.items.map((i) => i.tr), ['우육면', '루러우판']);
    expect(done.photoPath, '/photos/id0.jpg');
    expect(done.targetLang, 'ko');

    final request = model.requests.single;
    expect(request.model, 'claude-haiku-5-5');
    expect(request.thinking, isFalse);
    expect(request.tools, isEmpty);
    expect(request.system, TranslatePrompt.system);
    final user = request.messages.single as UserMessage;
    expect(user.text, contains('Hangul'));
    expect(user.attachments.single, isA<ImageAttachment>());
    expect(photos.crops.single.maxSide, sendMaxSide);
    expect(photos.crops.single.rect.left, closeTo(0.1, 1e-9));

    expect(usage.records.single.purpose, ChatUsagePurpose.translate);
    expect(usage.records.single.model, 'claude-haiku-5-5');
  });

  test('데이터 절약이면 작게 보낸다', () async {
    settings.dataSaver = true;
    final t = make(ScriptedTranslateModel([_meta, _item1, _end]));
    await finished((await t.start('/a.jpg', TranslateRect.full))!);
    expect(photos.crops.single.maxSide, saverMaxSide);
    expect(photos.crops.single.quality, saverQuality);
  });

  test('정확하게면 목록이 없어도 Sonnet', () async {
    settings.accurate = true;
    final model = ScriptedTranslateModel([_meta, _item1, _end]);
    await finished((await make(model).start('/a.jpg', TranslateRect.full))!);
    expect(model.requests.single.model, Translator.accurateFallback);
  });

  test('출력 상한이면 받은 데까지 partial', () async {
    final t = make(
      ScriptedTranslateModel([_meta, _item1], stop: StopKind.maxTokens),
    );
    final done = await finished((await t.start('/a.jpg', TranslateRect.full))!);
    expect(done.status, TranslationStatus.partial);
    expect(done.items, hasLength(1));
  });

  test('중간 오류 — 받은 게 있으면 partial, 없으면 failed', () async {
    final a = make(
      ScriptedTranslateModel([
        _meta,
        _item1,
      ], error: const ChatModelException(ChatModelErrorKind.network)),
    );
    expect(
      (await finished((await a.start('/a.jpg', TranslateRect.full))!)).status,
      TranslationStatus.partial,
    );
    final b = make(
      ScriptedTranslateModel(
        [],
        error: const ChatModelException(ChatModelErrorKind.server),
      ),
    );
    expect(
      (await finished((await b.start('/b.jpg', TranslateRect.full))!)).status,
      TranslationStatus.failed,
    );
  });

  test('글자 없음은 none · 사유를 note 로', () async {
    final t = make(
      ScriptedTranslateModel([_meta, '{"t":"none","reason":"글자가 없어요"}\n']),
    );
    final done = await finished((await t.start('/a.jpg', TranslateRect.full))!);
    expect(done.status, TranslationStatus.none);
    expect(done.note, '글자가 없어요');
  });

  test('첫 조각이 늦으면 시간 초과로 failed', () async {
    final never = Completer<void>();
    final t = make(ScriptedTranslateModel([_meta], hold: never.future))
      ..firstByteTimeout = const Duration(milliseconds: 50);
    final done = await finished((await t.start('/a.jpg', TranslateRect.full))!);
    expect(done.status, TranslationStatus.failed);
  });

  test('취소하면 받은 데까지 남는다', () async {
    final gate = Completer<void>();
    final model = _GatedModel(gate.future);
    final t = Translator(
      FakeChatModelRegistry({ChatVendor.anthropic: model}),
      chat,
      catalog,
      settings,
      repo,
      photos,
      usage,
      _Ids(),
      _Clock(),
    );
    final id = (await t.start('/a.jpg', TranslateRect.full))!;
    await repo.watch(id).firstWhere((x) => x!.items.isNotEmpty);
    expect(t.runningId, id);
    t.cancel(id);
    final done = await finished(id);
    expect(done.status, TranslationStatus.partial);
    expect(done.items, hasLength(1));
    expect(t.runningId, isNull);
  });

  test('다시 — 줄을 지우고 새 모델로 받는다', () async {
    final first = make(ScriptedTranslateModel([_meta, _item1, _end]));
    final id = (await first.start('/a.jpg', TranslateRect.full))!;
    await finished(id);

    final model = ScriptedTranslateModel([_meta, _item2, _end]);
    final again = make(model);
    expect(await again.retry(id, accurate: true), isTrue);
    final done = await finished(id);
    expect(done.items.single.orig, '滷肉飯');
    expect(done.model, Translator.accurateFallback);
  });

  test('받는 중에 다시 — 앞 실행의 마무리가 새 실행을 덮지 않는다', () async {
    final gate = Completer<void>();
    final slow = make(_GatedModel(gate.future));
    final id = (await slow.start('/a.jpg', TranslateRect.full))!;
    await repo.watch(id).firstWhere((x) => x!.items.isNotEmpty);

    // 앞 실행은 gate 에서 멈춰 있다. 다시 하면 줄을 비우고 받는 중으로 돌아간다.
    expect(await slow.retry(id), isTrue);
    final after = (await repo.get(id))!;
    expect(after.status, TranslationStatus.streaming);
    expect(after.lines, isEmpty);
    gate.complete();
    // 새 실행이 끝까지 받아 done — 앞 실행의 partial 로 덮이지 않는다.
    final done = await finished(id);
    expect(done.status, TranslationStatus.done);
  });

  test('사진을 못 들여오면 null · 아무것도 남기지 않는다', () async {
    photos.failImport = StateError('disk');
    final id = await make(
      ScriptedTranslateModel([]),
    ).start('/a.jpg', TranslateRect.full);
    expect(id, isNull);
    expect(await repo.watchAll().first, isEmpty);
  });

  test('settleInterrupted — 받던 건을 정리한다', () async {
    await repo.create(
      Translation(
        id: 'x',
        createdAt: DateTime(2026),
        photoPath: '/p.jpg',
        rect: TranslateRect.full,
        targetLang: 'ko',
        model: 'm',
        status: TranslationStatus.streaming,
      ),
    );
    await repo.create(
      Translation(
        id: 'y',
        createdAt: DateTime(2026),
        photoPath: '/p.jpg',
        rect: TranslateRect.full,
        targetLang: 'ko',
        model: 'm',
        status: TranslationStatus.streaming,
      ),
    );
    await repo.addLine('y', 0, const TranslationLine.item(orig: 'a', tr: 'b'));
    await make(ScriptedTranslateModel([])).settleInterrupted();
    expect((await repo.get('x'))!.status, TranslationStatus.failed);
    expect((await repo.get('y'))!.status, TranslationStatus.partial);
  });
}

/// 한 항목을 낸 뒤 [gate] 가 끝날 때까지 멈추는 모델.
class _GatedModel extends ScriptedTranslateModel {
  _GatedModel(this.gate) : super(const []);

  final Future<void> gate;

  @override
  Stream<ModelEvent> stream(ModelRequest request) async* {
    yield const ModelEvent.textDelta(_meta);
    yield const ModelEvent.textDelta(_item1);
    await gate;
    yield const ModelEvent.textDelta(_end);
  }
}
