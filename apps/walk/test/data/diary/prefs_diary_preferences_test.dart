import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/data/diary/prefs_diary_preferences.dart';
import 'package:walk/domain/chat/chat_vendor.dart';
import 'package:walk/domain/diary/draft/draft_style.dart';
import 'package:walk/domain/diary/entity/trash_retention.dart';

Future<PrefsDiaryPreferences> _prefs([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return PrefsDiaryPreferences(await SharedPreferences.getInstance());
}

void main() {
  test('저장한 적이 없으면 7일', () async {
    final prefs = await _prefs();

    expect(prefs.trashRetention, TrashRetention.day7);
  });

  test('저장한 값을 새 인스턴스에서 다시 읽는다', () async {
    final writer = await _prefs();

    await writer.setTrashRetention(TrashRetention.never);

    final reader = PrefsDiaryPreferences(await SharedPreferences.getInstance());
    expect(reader.trashRetention, TrashRetention.never);
  });

  test('타입이 다른 값이면 기본값', () async {
    final prefs = await _prefs({PrefsDiaryPreferences.trashRetentionKey: 7});

    expect(prefs.trashRetention, TrashRetention.day7);
  });

  test('모르는 이름이면 기본값', () async {
    final prefs = await _prefs({
      PrefsDiaryPreferences.trashRetentionKey: 'day365',
    });

    expect(prefs.trashRetention, TrashRetention.day7);
  });

  group('자동 초안', () {
    test('저장한 적이 없으면 일기체 · 사진 보내지 않음', () async {
      final prefs = await _prefs();

      expect(prefs.draftStyle, DraftStyle.diary);
      expect(prefs.draftIncludePhotos, isFalse);
    });

    test('문체 · 사진 기본값을 저장하고 새 인스턴스에서 다시 읽는다', () async {
      final writer = await _prefs();

      await writer.setDraftStyle(DraftStyle.memo);
      await writer.setDraftIncludePhotos(true);

      final reader = PrefsDiaryPreferences(
        await SharedPreferences.getInstance(),
      );
      expect(reader.draftStyle, DraftStyle.memo);
      expect(reader.draftIncludePhotos, isTrue);
    });

    test(
      '키는 walk.diary.draft.style · walk.diary.draft.includePhotos',
      () async {
        final prefs = await _prefs({
          'walk.diary.draft.style': 'sns',
          'walk.diary.draft.includePhotos': true,
        });

        expect(prefs.draftStyle, DraftStyle.sns);
        expect(prefs.draftIncludePhotos, isTrue);
      },
    );

    test('모르는 문체 · 타입이 다른 값이면 기본값', () async {
      final unknown = await _prefs({
        PrefsDiaryPreferences.draftStyleKey: 'haiku',
        PrefsDiaryPreferences.draftIncludePhotosKey: 'yes',
      });
      expect(unknown.draftStyle, DraftStyle.diary);
      expect(unknown.draftIncludePhotos, isFalse);

      final wrongType = await _prefs({PrefsDiaryPreferences.draftStyleKey: 3});
      expect(wrongType.draftStyle, DraftStyle.diary);
    });
  });

  group('해시태그 자동 달기', () {
    test('저장한 적이 없으면 켬', () async {
      expect((await _prefs()).draftAutoTags, isTrue);
    });

    test('끄면 저장하고 새 인스턴스에서 다시 읽는다 — 키는 walk.diary.draft.autoTags', () async {
      await (await _prefs()).setDraftAutoTags(false);

      final reader = PrefsDiaryPreferences(
        await SharedPreferences.getInstance(),
      );
      expect(reader.draftAutoTags, isFalse);
      expect(
        PrefsDiaryPreferences.draftAutoTagsKey,
        'walk.diary.draft.autoTags',
      );
    });

    test('타입이 다른 값이면 기본값(켬)', () async {
      final prefs = await _prefs({
        PrefsDiaryPreferences.draftAutoTagsKey: 'no',
      });

      expect(prefs.draftAutoTags, isTrue);
    });
  });

  group('AI 스토리 고르기', () {
    test('기본은 켬 · 동의 없음', () async {
      final prefs = await _prefs();
      expect(prefs.storyAiOff, isFalse);
      expect(prefs.storyAiVendor, isNull);
    });

    test('저장한 값을 다시 읽는다', () async {
      final prefs = await _prefs();
      await prefs.setStoryAiOff(true);
      await prefs.setStoryAiVendor(ChatVendor.openai);
      expect(prefs.storyAiOff, isTrue);
      expect(prefs.storyAiVendor, ChatVendor.openai);
    });

    test('타입이 다르거나 모르는 벤더면 기본값', () async {
      final prefs = await _prefs({
        PrefsDiaryPreferences.storyAiOffKey: 'yes',
        PrefsDiaryPreferences.storyAiVendorKey: 'gemini',
      });
      expect(prefs.storyAiOff, isFalse);
      expect(prefs.storyAiVendor, isNull);
    });
  });

  group('위치 자동 기록 · 장소 묶음 채우기(스펙 2026-12-17)', () {
    test('기본은 자동 기록 켬 · 채우기 안 함, 타입이 다르면 기본값', () async {
      final prefs = await _prefs({
        PrefsDiaryPreferences.spotsBackfilledKey: 'yes',
      });
      expect(prefs.autoLocation, isTrue);
      expect(prefs.spotsBackfilled, isFalse);
    });

    test('저장하고 새 인스턴스에서 다시 읽는다', () async {
      final prefs = await _prefs();
      await prefs.setAutoLocation(false);
      await prefs.setSpotsBackfilled(true);

      final reader = PrefsDiaryPreferences(
        await SharedPreferences.getInstance(),
      );
      expect(reader.autoLocation, isFalse);
      expect(reader.spotsBackfilled, isTrue);
      expect(PrefsDiaryPreferences.autoLocationKey, 'walk.diary.autoLocation');
    });
  });
}
