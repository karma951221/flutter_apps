import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/chat/entity/wiki_note.dart';
import 'package:walk/domain/chat/usecase/chat_session.dart';
import 'package:walk/domain/chat/memory/diary_memorizer.dart';
import 'package:walk/domain/chat/memory/memory_notices.dart';
import 'package:walk/domain/chat/usecase/wiki_distiller.dart';
import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/repository/diary_repository.dart';

import '../../../support/diary_fixtures.dart';
import '../../../support/fake_chat_memory.dart';
import '../../../support/fake_chat_settings.dart';
import '../../../support/fake_wiki_repository.dart';

class _Distiller extends Mock implements WikiDistiller {}

/// updatedAt 으로 고르는 것만 하는 일기.
class _Diary implements DiaryRepository {
  final entries = <DiaryEntry>[];
  final sinces = <DateTime>[];

  @override
  Future<List<DiaryEntry>> entriesChangedSince(
    DateTime since, {
    required int limit,
  }) async {
    sinces.add(since);
    final out = [
      for (final e in entries)
        if (e.updatedAt.isAfter(since)) e,
    ]..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    return out.take(limit).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _t0 = DateTime(2026, 12, 16, 9);

DiaryEntry _entry(String id, DateTime updatedAt, {String body = '본문'}) =>
    DiaryEntry(
      id: id,
      storyId: 'daily',
      body: body,
      occurredAt: updatedAt,
      createdAt: updatedAt,
      updatedAt: updatedAt,
      media: const [],
      tags: const [],
    );

WikiDistillResult _create(String title) => WikiDistillResult.candidates([
  WikiCandidate.create(title: title, summary: '요약', body: '본문'),
]);

void main() {
  late _Distiller distiller;
  late _Diary diary;
  late FakeWikiRepository wiki;
  late FakeChatSettings settings;
  late FakeChatMemorySettings memory;
  late FakeMemorySchedule schedule;
  late MemoryNotices notices;
  late MutableClock clock;
  late DiaryMemorizer memorizer;

  setUpAll(() => registerFallbackValue(<DiaryEntry>[]));

  setUp(() {
    distiller = _Distiller();
    diary = _Diary();
    wiki = FakeWikiRepository();
    settings = FakeChatSettings('sk-ant-test')
      ..consentedVendor = ChatVendor.anthropic;
    memory = FakeChatMemorySettings();
    schedule = FakeMemorySchedule();
    notices = MemoryNotices();
    clock = MutableClock(_t0);
    memorizer = DiaryMemorizer(
      distiller,
      diary,
      wiki,
      settings,
      memory,
      schedule,
      notices,
      clock,
    );
    when(
      () => distiller.memorizeDiary(
        entries: any(named: 'entries'),
        forgotten: any(named: 'forgotten'),
      ),
    ).thenAnswer((_) async => _create('카페 취향'));
  });

  List<DiaryEntry> sent() =>
      verify(
            () => distiller.memorizeDiary(
              entries: captureAny(named: 'entries'),
              forgotten: any(named: 'forgotten'),
            ),
          ).captured.single
          as List<DiaryEntry>;

  void neverSent() => verifyNever(
    () => distiller.memorizeDiary(
      entries: any(named: 'entries'),
      forgotten: any(named: 'forgotten'),
    ),
  );

  group('처음 · 정리 위치', () {
    test('처음에는 최근 14일만 보고, 성공하면 보낸 마지막 편까지로 넘긴다', () async {
      diary.entries.addAll([
        _entry('old', _t0.subtract(const Duration(days: 20))),
        _entry('a', _t0.subtract(const Duration(days: 3))),
        _entry('b', _t0.subtract(const Duration(days: 1))),
      ]);

      await memorizer.run();

      expect(diary.sinces.single, _t0.subtract(DiaryMemorizer.initialWindow));
      expect([for (final e in sent()) e.id], ['a', 'b']);
      expect(schedule.diaryWatermark, _t0.subtract(const Duration(days: 1)));
      final note = wiki.stored.single;
      expect(note.title, '카페 취향');
      expect(note.autoMemory, isTrue);
      expect(note.sourceConversationId, isNull);
      expect(notices.pending, const MemorizeOutcome(created: 1));
    });

    test('정리 위치가 있으면 그 뒤만 본다', () async {
      final mark = _t0.subtract(const Duration(days: 2));
      schedule.diaryWatermark = mark;
      diary.entries.addAll([
        _entry('a', _t0.subtract(const Duration(days: 3))),
        _entry('b', _t0.subtract(const Duration(hours: 5))),
      ]);

      await memorizer.run();

      expect(diary.sinces.single, mark);
      expect([for (final e in sent()) e.id], ['b']);
    });

    test('글자 상한을 넘는 편은 다음으로 미루고 정리 위치도 거기까지', () async {
      final long = 'ㄱ' * (DiaryMemorizer.maxChars - 10);
      diary.entries.addAll([
        _entry('a', _t0.subtract(const Duration(days: 2)), body: long),
        _entry('b', _t0.subtract(const Duration(days: 1)), body: '열한 글자가 넘는 본문'),
      ]);

      await memorizer.run();

      expect([for (final e in sent()) e.id], ['a']);
      expect(schedule.diaryWatermark, _t0.subtract(const Duration(days: 2)));
    });
  });

  group('하루 한 번', () {
    test('하루 안에 다시 부르면 돌지 않고, 하루가 지나면 돈다', () async {
      diary.entries.add(_entry('a', _t0.subtract(const Duration(hours: 1))));
      await memorizer.run();
      expect(schedule.diaryTriedAt, _t0);

      diary.entries.add(_entry('b', _t0.add(const Duration(hours: 1))));
      clock.value = _t0.add(const Duration(hours: 23));
      await memorizer.run();
      expect(diary.sinces, hasLength(1));

      clock.value = _t0.add(const Duration(hours: 24));
      await memorizer.run();
      expect(diary.sinces, hasLength(2));
    });

    test('force(지금 정리)는 하루 규칙만 건너뛴다', () async {
      schedule.diaryTriedAt = _t0.subtract(const Duration(hours: 1));
      diary.entries.add(_entry('a', _t0.subtract(const Duration(hours: 2))));

      await memorizer.run();
      neverSent();

      await memorizer.run(force: true);
      expect([for (final e in sent()) e.id], ['a']);
    });

    test('새 일기가 없으면 보내지 않고 시도는 한 것으로 둔다', () async {
      await memorizer.run();

      neverSent();
      expect(schedule.diaryTriedAt, _t0);
      expect(schedule.diaryWatermark, isNull);
    });
  });

  group('막는 것', () {
    test('잠겨 있으면(canRun false) 읽지도 보내지도 않는다', () async {
      diary.entries.add(_entry('a', _t0.subtract(const Duration(hours: 1))));

      await memorizer.run(canRun: () => false);

      expect(diary.sinces, isEmpty);
      neverSent();
      expect(schedule.diaryTriedAt, isNull);
    });

    test('정리하는 사이 잠기면 위키에 쓰지 않고 정리 위치도 그대로', () async {
      diary.entries.add(_entry('a', _t0.subtract(const Duration(hours: 1))));
      var unlocked = true;
      when(
        () => distiller.memorizeDiary(
          entries: any(named: 'entries'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer((_) async {
        unlocked = false;
        return _create('카페 취향');
      });

      await memorizer.run(canRun: () => unlocked);

      expect(wiki.stored, isEmpty);
      expect(schedule.diaryWatermark, isNull);
    });

    test('스위치가 꺼졌거나 키 · 동의가 없으면 돌지 않는다', () async {
      diary.entries.add(_entry('a', _t0.subtract(const Duration(hours: 1))));
      memory.diaryMemory = false;
      await memorizer.run(force: true);
      memory.diaryMemory = true;
      settings.consentedVendor = null;
      await memorizer.run();
      settings
        ..consentedVendor = ChatVendor.anthropic
        ..key = null;
      await memorizer.run();

      neverSent();
      expect(schedule.diaryTriedAt, isNull);
    });
  });

  group('실패', () {
    test('키 · 네트워크 실패면 정리 위치를 넘기지 않는다', () async {
      diary.entries.add(_entry('a', _t0.subtract(const Duration(hours: 1))));
      when(
        () => distiller.memorizeDiary(
          entries: any(named: 'entries'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer(
        (_) async => const WikiDistillResult.failed(ChatFailure.network),
      );

      await memorizer.run();

      expect(schedule.diaryWatermark, isNull);
      expect(schedule.diaryTriedAt, _t0);
      expect(wiki.stored, isEmpty);
    });

    test('응답을 못 읽으면 3번째 시도에 정리 위치를 넘긴다', () async {
      final at = _t0.subtract(const Duration(hours: 1));
      diary.entries.add(_entry('a', at));
      when(
        () => distiller.memorizeDiary(
          entries: any(named: 'entries'),
          forgotten: any(named: 'forgotten'),
        ),
      ).thenAnswer((_) async => const WikiDistillResult.unparsable());

      await memorizer.run(force: true);
      await memorizer.run(force: true);
      expect(schedule.diaryWatermark, isNull);
      await memorizer.run(force: true);
      expect(schedule.diaryWatermark, at);
    });
  });

  test('지운 제목은 다시 만들지 않고, 지운 제목을 요청에 넘긴다', () async {
    diary.entries.add(_entry('a', _t0.subtract(const Duration(hours: 1))));
    await memory.forget('카페 취향');

    await memorizer.run();

    expect(wiki.stored, isEmpty);
    final forgotten =
        verify(
              () => distiller.memorizeDiary(
                entries: any(named: 'entries'),
                forgotten: captureAny(named: 'forgotten'),
              ),
            ).captured.single
            as List<String>;
    expect(forgotten, ['카페 취향']);
    expect(schedule.diaryWatermark, isNotNull);
  });

  test('다시 켜면 지금까지의 일기를 정리한 것으로 둔다', () async {
    memory.diaryMemory = false;

    await memorizer.setEnabled(true);

    expect(memory.diaryMemory, isTrue);
    expect(schedule.diaryWatermark, _t0);
  });

  test('켜져 있던 채로 다시 켜도 정리 위치는 그대로', () async {
    await memorizer.setEnabled(true);

    expect(schedule.diaryWatermark, isNull);
  });

  test('고친 메모는 updated 로 센다', () async {
    wiki.stored = [wikiNote(1, title: '카페 취향', body: '옛 이야기')];
    diary.entries.add(_entry('a', _t0.subtract(const Duration(hours: 1))));

    await memorizer.run();

    expect(wiki.stored.single.body, '옛 이야기\n본문');
    expect(notices.pending, const MemorizeOutcome(updated: 1));
  });
}
