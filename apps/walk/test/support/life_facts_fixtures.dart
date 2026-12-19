import 'package:walk/domain/diary/entity/diary_entry.dart';
import 'package:walk/domain/diary/entity/entry_location.dart';

/// 기간 기록 테스트용 일기 한 편.
DiaryEntry lifeEntry(
  String id,
  DateTime at, {
  String body = '',
  String? place,
  String storyId = 'daily',
}) => DiaryEntry(
  id: id,
  storyId: storyId,
  body: body,
  occurredAt: at,
  createdAt: at,
  updatedAt: at,
  location: place == null ? null : EntryLocation(placeName: place),
  media: const [],
  tags: const [],
);
