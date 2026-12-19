import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/wiki_note.dart';
import 'package:walk/domain/chat/memory/memory_notices.dart';
import 'package:walk/domain/chat/memory/taste_profiler.dart';
import 'package:walk/domain/chat/memory/taste_signals.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/domain/chat/usecase/wiki_distiller.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_chat_memory.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_wiki_repository.dart';

class _Distiller extends Mock implements WikiDistiller {}

class _Signals extends Mock implements TasteSignals {}

final _t0 = DateTime(2026, 12, 16, 9);

WikiDistillResult _profile(String body) => WikiDistillResult.candidates([
  WikiCandidate.create(title: '아무 제목', summary: '커피와 걷기', body: body),
]);

void main() {
  late _Distiller distiller;
  late _Signals signals;
  late FakeWikiRepository wiki;
  late FakeChatSettings settings;
  late FakeChatMemorySettings memory;
  late FakeMemorySchedule schedule;
  late MemoryNotices notices;
  late MutableClock clock;
  late TasteProfiler profiler;

  setUp(() {
    distiller = _Distiller();
    signals = _Signals();
    wiki = FakeWikiRepository([
      wikiNote(2, title: '카페', body: '라떼를 좋아한다 [[일기:e1]] [[1]]'),
      wikiNote(1, title: '러닝', body: '주말 아침에 뛴다'),
    ]);
    settings = FakeChatSettings('sk-ant-test')
      ..consentedVendor = ChatVendor.anthropic;
    memory = FakeChatMemorySettings();
    schedule = FakeMemorySchedule();
    notices = MemoryNotices();
    clock = MutableClock(_t0);
    profiler = TasteProfiler(
      distiller,
      wiki,
      settings,
      memory,
      schedule,
      signals,
      notices,
      clock,
    );
    when(() => signals.collect()).thenAnswer(
      (_) async => ['- 일기에 많이 단 태그: #카페 12'],
    );
    when(
      () => distiller.profileTaste(
        material: any(named: 'material'),
        noteIds: any(named: 'noteIds'),
        entryIds: any(named: 'entryIds'),
      ),
    ).thenAnswer((_) async => _profile('[음식]\n- 라떼 [[2]]'));
  });

  ({String material, Set<int> noteIds, Set<String> entryIds}) sent() {
    final captured = verify(
      () => distiller.profileTaste(
        material: captureAny(named: 'material'),
        noteIds: captureAny(named: 'noteIds'),
        entryIds: captureAny(named: 'entryIds'),
      ),
    ).captured;
    return (
      material: captured[0] as String,
      noteIds: captured[1] as Set<int>,
      entryIds: captured[2] as Set<String>,
    );
  }

  void neverSent() => verifyNever(
    () => distiller.profileTaste(
      material: any(named: 'material'),
      noteIds: any(named: 'noteIds'),
      entryIds: any(named: 'entryIds'),
    ),
  );

  List<WikiNote> pinned() => [
    for (final n in wiki.stored)
      if (n.pinned) n,
  ];

  test('위키 메모와 기록 모음으로 고정 메모 하나를 만든다', () async {
    await profiler.run();

    final request = sent();
    expect(request.material, contains('<note id="2" title="카페">'));
    expect(request.material, contains('- 일기에 많이 단 태그: #카페 12'));
    expect(request.noteIds, {1, 2});
    expect(request.entryIds, {'e1'});
    final note = pinned().single;
    expect(note.title, TasteProfiler.title);
    expect(note.kind, WikiNoteKind.tasteProfile);
    expect(note.autoMemory, isTrue);
    expect(note.body, '[음식]\n- 라떼 [[2]]');
    expect(notices.pending, const MemorizeOutcome(created: 1));
    expect(schedule.tasteTriedAt, _t0);
  });

  test('다시 돌면 같은 메모를 고쳐 쓴다 — 지금 프로필을 자료에 싣고, 자료에는 빼고', () async {
    await profiler.run();
    clock.value = _t0.add(TasteProfiler.interval);
    when(
      () => distiller.profileTaste(
        material: any(named: 'material'),
        noteIds: any(named: 'noteIds'),
        entryIds: any(named: 'entryIds'),
      ),
    ).thenAnswer((_) async => _profile('[활동]\n- 러닝 [[1]]'));
    clearInteractions(distiller);

    await profiler.run();

    final request = sent();
    expect(request.material, contains('<current_profile>\n[음식]\n- 라떼 [[2]]'));
    expect(request.noteIds, isNot(contains(pinned().single.id)));
    expect(pinned(), hasLength(1));
    expect(pinned().single.body, '[활동]\n- 러닝 [[1]]');
    expect(notices.take(), const MemorizeOutcome(created: 1, updated: 1));
  });

  test('일주일 안에는 다시 돌지 않는다(force 는 돈다)', () async {
    await profiler.run();
    clearInteractions(distiller);

    clock.value = _t0.add(const Duration(days: 6, hours: 23));
    await profiler.run();
    neverSent();

    await profiler.run(force: true);
    sent();
  });

  test('스위치가 꺼졌으면(사용자가 지움) 돌지 않고, 다시 켜면 다음 기회에 바로 돈다', () async {
    schedule.tasteTriedAt = _t0;
    memory.tasteProfile = false;
    await profiler.run(force: true);
    neverSent();

    await profiler.setEnabled(true);
    expect(memory.tasteProfile, isTrue);
    expect(schedule.tasteTriedAt, isNull);
    await profiler.run();
    sent();
  });

  test('잠겨 있으면 · 키 · 동의가 없으면 돌지 않는다', () async {
    await profiler.run(canRun: () => false);
    settings.consentedVendor = null;
    await profiler.run();

    neverSent();
    expect(schedule.tasteTriedAt, isNull);
  });

  test('정리 사이 잠기거나 꺼지면 쓰지 않는다', () async {
    var unlocked = true;
    when(
      () => distiller.profileTaste(
        material: any(named: 'material'),
        noteIds: any(named: 'noteIds'),
        entryIds: any(named: 'entryIds'),
      ),
    ).thenAnswer((_) async {
      unlocked = false;
      return _profile('x');
    });

    await profiler.run(canRun: () => unlocked);
    expect(pinned(), isEmpty);

    unlocked = true;
    when(
      () => distiller.profileTaste(
        material: any(named: 'material'),
        noteIds: any(named: 'noteIds'),
        entryIds: any(named: 'entryIds'),
      ),
    ).thenAnswer((_) async {
      memory.tasteProfile = false;
      return _profile('x');
    });
    await profiler.run(force: true);
    expect(pinned(), isEmpty);
  });

  test('자료가 없으면 보내지 않는다', () async {
    wiki.stored = [];
    when(() => signals.collect()).thenAnswer((_) async => const []);

    await profiler.run();

    neverSent();
    expect(schedule.tasteTriedAt, _t0);
  });

  test('키 · 네트워크 실패면 하루 뒤에 다시 본다', () async {
    when(
      () => distiller.profileTaste(
        material: any(named: 'material'),
        noteIds: any(named: 'noteIds'),
        entryIds: any(named: 'entryIds'),
      ),
    ).thenAnswer(
      (_) async => const WikiDistillResult.failed(ChatFailure.network),
    );

    await profiler.run();
    clearInteractions(distiller);

    clock.value = _t0.add(const Duration(hours: 23));
    await profiler.run();
    neverSent();
    clock.value = _t0.add(TasteProfiler.retryAfterFailure);
    await profiler.run();
    sent();
  });

  test('지운 제목(forgottenTitles)은 보지 않는다 — 프로필은 스위치로만 끈다', () async {
    await memory.forget(TasteProfiler.title);

    await profiler.run();

    expect(pinned(), hasLength(1));
  });

  test('자료의 위키 메모는 글자 상한까지만, 최근 고친 것부터', () async {
    final long = 'ㄱ' * (TasteProfiler.maxMaterialChars - 40);
    wiki.stored = [
      wikiNote(3, title: '긴 메모', body: long),
      wikiNote(2, title: '빠질 메모', body: '본문'),
    ];

    await profiler.run();

    final request = sent();
    expect(request.noteIds, {3});
    expect(request.material, isNot(contains('빠질 메모')));
  });
}
