import 'package:freezed_annotation/freezed_annotation.dart';

import 'story.dart';

part 'story_bundle.freezed.dart';

/// 같은 날 기록을 한 스토리로 묶은 결과(스펙 2026-12-16). 되돌리기에 쓴다.
@freezed
class StoryBundle with _$StoryBundle {
  /// 새로 만든 자동 스토리.
  @override
  final Story story;

  /// 옮긴 기록 id → 옮기기 전 스토리 id.
  @override
  final Map<String, String> previousStoryIds;

  const StoryBundle({required this.story, required this.previousStoryIds});

  /// 묶은 기록 수.
  int get count => previousStoryIds.length;
}
