import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/diary/entity/diary_entry.dart';
import '../../../domain/diary/entity/named_count.dart';
import '../../../domain/diary/entity/story.dart';

part 'diary_search_state.freezed.dart';

/// 검색 화면(스펙 §6.4). 입력 하나로 글 · 스토리 · 해시태그 · 장소를 함께 찾고, 화면은 이
/// 네 묶음을 한 목록에 섹션으로 보인다.
@freezed
class DiarySearchState with _$DiarySearchState {
  /// 입력칸 그대로(바로 바뀐다).
  @override
  final String query;

  /// 지금 결과가 가리키는 검색어 — [query] 를 trim 한 값으로, 디바운스 뒤 네 묶음의 첫 결과가
  /// 모두 오면 바뀐다. 결과 강조에 쓴다.
  @override
  final String searched;

  /// 이름이 일치하는 해시태그, 쓴 횟수 → 최근 사용 순.
  @override
  final List<NamedCount> tags;

  /// 이름이 일치하는 장소, 쓴 횟수 → 최근 사용 순.
  @override
  final List<NamedCount> places;

  /// 제목이 일치하는 스토리와 기록 수, `StoryOrder` 순.
  @override
  final List<({Story story, int count})> stories;

  /// 본문이 일치하는 기록, 최신순.
  @override
  final List<DiaryEntry> bodyResults;

  /// 지금 조회의 첫 결과를 아직 다 받지 못했다.
  @override
  final bool loading;

  /// 조회하지 못했다. 입력을 바꾸면 다시 시도한다.
  @override
  final bool failed;

  const DiarySearchState({
    this.query = '',
    this.searched = '',
    this.tags = const [],
    this.places = const [],
    this.stories = const [],
    this.bodyResults = const [],
    this.loading = false,
    this.failed = false,
  });

  /// 네 묶음 모두 비었다.
  bool get isEmpty =>
      tags.isEmpty && places.isEmpty && stories.isEmpty && bodyResults.isEmpty;
}
