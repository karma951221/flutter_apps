import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/chat_model.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/persona/import/persona_source.dart';
import 'package:walk/domain/chat/persona/persona_trait.dart';
import 'package:walk/presentation/chat/persona/cubit/persona_import_cubit.dart';
import 'package:walk/presentation/chat/persona/cubit/persona_import_state.dart';

import '../../../../support/fake_persona_import.dart';
import '../persona_import_harness.dart';

class _SlowFetcher implements PersonaSourceFetcher {
  final gate = Completer<List<SourceDoc>>();

  @override
  Future<List<SourceDoc>> fetch(Uri url) => gate.future;
}

void main() {
  final h = PersonaImportHarness();
  late PersonaImportCubit cubit;

  setUp(() async {
    await h.setUp();
    cubit = PersonaImportCubit(h.fetcher, h.importer, h.personaSettings);
    await cubit.load();
  });
  tearDown(() => cubit.close());

  void reply(List<Map<String, Object?>> traits) =>
      h.model.replies.add(scriptedReply(jsonEncode({'traits': traits})));

  test('링크 → 받기 → 뽑기 → 후보, 기본 체크는 취향 · 판단만', () async {
    reply([
      {'category': 'style', 'text': '핵심만 짧게 듣고 싶어 한다'},
      {'category': 'taste', 'text': '조용한 카페를 좋아한다'},
      {'category': 'decision', 'text': '가까운 곳을 먼저 고른다'},
      {'category': 'avoid', 'text': '줄 서는 것을 싫어한다'},
    ]);

    await cubit.start('blog.naver.com/karma');

    expect(h.fetcher.urls.single.toString(), 'https://blog.naver.com/karma');
    expect(cubit.state.phase, PersonaImportPhase.review);
    expect(cubit.state.docCount, 1);
    expect(cubit.state.candidates, hasLength(4));
    expect(cubit.state.selected, {1, 2});
    expect(cubit.state.freeSlots, maxPersonaTraits);
  });

  test('잘못된 주소 · 받기 실패는 입력에 오류로 남는다', () async {
    await cubit.start('ftp://x');
    expect(cubit.state.error, PersonaImportError.invalidUrl);
    expect(h.fetcher.urls, isEmpty);

    h.fetcher.failure = PersonaFetchFailure.empty;
    await cubit.start('https://example.com');
    expect(cubit.state.phase, PersonaImportPhase.input);
    expect(cubit.state.error, PersonaImportError.empty);
    expect(h.model.requests, isEmpty);
  });

  test('붙여 넣은 글은 받지 않고 바로 뽑는다', () async {
    cubit.setMode(PersonaImportMode.text);
    await cubit.start('  나는 걷는 걸 좋아한다  ');
    expect(h.fetcher.urls, isEmpty);
    expect(
      (h.model.requests.single.messages.single as UserMessage).text,
      contains('나는 걷는 걸 좋아한다'),
    );
    expect(cubit.state.phase, PersonaImportPhase.review);
    expect(cubit.state.candidates, isEmpty);
  });

  test('키 · 동의가 없거나 AI 가 실패하면 오류', () async {
    h.settings.consentedVendor = null;
    await cubit.load();
    expect(cubit.state.ready, isFalse);
    await cubit.start('https://example.com');
    expect(cubit.state.error, PersonaImportError.notReady);

    h.settings.consentedVendor = ChatVendor.anthropic;
    h.model.replies.add(scriptedReply('몰라요'));
    await cubit.start('https://example.com');
    expect(cubit.state.error, PersonaImportError.aiFailed);
  });

  test('취소하면 늦게 온 결과를 버린다', () async {
    final slow = _SlowFetcher();
    final c = PersonaImportCubit(slow, h.importer, h.personaSettings);
    addTearDown(c.close);
    final running = c.start('https://example.com');
    await pumpEventQueue();
    expect(c.state.phase, PersonaImportPhase.fetching);

    c.cancel();
    slow.gate.complete(const [SourceDoc(title: '', text: '글')]);
    await running;

    expect(c.state.phase, PersonaImportPhase.input);
    expect(h.model.requests, isEmpty);
  });

  test('체크를 바꾸고 저장하면 고른 것만 저장한다 · 뒤로', () async {
    reply([
      {'category': 'taste', 'text': '조용한 카페를 좋아한다'},
      {'category': 'avoid', 'text': '줄 서는 것을 싫어한다'},
    ]);
    await cubit.start('https://example.com');
    cubit.toggle(0);
    cubit.toggle(1);

    final saved = await cubit.save();

    expect(saved, (added: 1, refreshed: 0, skipped: 0));
    expect(h.persona.stored.single.text, '줄 서는 것을 싫어한다');

    cubit.back();
    expect(cubit.state.phase, PersonaImportPhase.input);
    expect(cubit.state.candidates, isEmpty);
  });

  test('자리가 모자라면 overflow 를 센다', () async {
    for (var i = 1; i < maxPersonaTraits; i++) {
      h.persona.stored.add(
        PersonaTrait(
          id: i,
          category: PersonaCategory.taste,
          text: '성향 $i',
          strength: 2,
          evidenceCount: 1,
          createdAt: h.now,
          lastSeenAt: h.now,
        ),
      );
    }
    reply([
      {'category': 'taste', 'text': '새 하나'},
      {'category': 'taste', 'text': '새 둘'},
      {'category': 'taste', 'text': '성향 3'},
    ]);
    await cubit.start('https://example.com');

    expect(cubit.state.freeSlots, 1);
    expect(cubit.state.selectedNew, 2);
    expect(cubit.state.overflow, 1);
  });

  test('첫 전송 확인은 한 번만', () async {
    expect(cubit.needsConsent, isTrue);
    await cubit.consent();
    expect(cubit.needsConsent, isFalse);
  });
}
