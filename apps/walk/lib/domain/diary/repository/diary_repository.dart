import 'package:core/core.dart';

import '../entity/diary_entry.dart';
import '../entity/diary_usage.dart';
import '../entity/entry_draft.dart';
import '../entity/entry_filter.dart';
import '../entity/named_count.dart';
import '../entity/spot.dart';
import '../entity/story.dart';
import '../entity/story_bundle.dart';

/// 일기 저장소. 규칙 위반은 `Failure.validation(field: DiaryFailure.x.name)`,
/// 없는 id 는 `Failure.notFound()`, 저장 오류는 `Failure.unknown`.
abstract interface class DiaryRepository {
  // 스토리

  /// 전체(닫힌 것 포함). 정렬은 `StoryOrder` 가 한다.
  Stream<List<Story>> watchStories();

  /// endedAt 이 있으면 닫힌 스토리로 만든다.
  Future<Result<Story>> createStory({
    required String title,
    required DateTime startedAt,
    DateTime? endedAt,
  });

  /// 이름 · 상태 · endedAt · coverMediaId · autoCreated 를 저장한다.
  Future<Result<Story>> updateStory(Story story);

  /// 스토리 삭제: 기록 전부 deletedAt=now 후 스토리 행 삭제. FK 때문에 기록이
  /// 지워진 스토리 id 를 가리킬 수 없으므로 **storyId 를 'daily' 로 바꾸고 원래
  /// 스토리 id 는 버린다**(복원하면 '일상'). 이미 휴지통이던 기록은 deletedAt 을
  /// 유지한다. 기본 스토리면 defaultStoryLocked.
  Future<Result<void>> deleteStory(String id);

  // 기록

  /// 휴지통 제외, occurredAt 내림차순, 같으면 createdAt 내림차순.
  Stream<List<DiaryEntry>> watchEntries(EntryFilter filter);

  /// 휴지통 기록도 돌려준다.
  Future<Result<DiaryEntry>> entry(String id);

  /// id · createdAt = updatedAt = now 를 채우고, 스토리 lastPostedAt = now.
  /// 닫힌 스토리에는 `storyClosed`.
  Future<Result<DiaryEntry>> createEntry(EntryDraft draft);

  /// updatedAt = now, createdAt 은 그대로. 휴지통 기록은 notFound(복원 전까지 읽기만). 스토리를 바꾸면 새 스토리
  /// lastPostedAt = now. 닫힌 스토리로도 옮길 수 있다(지난 여행 정리, R23) — 스토리는 닫힌 채.
  /// 없는 스토리면 notFound.
  Future<Result<DiaryEntry>> updateEntry(String id, EntryDraft draft);

  /// 기록들(휴지통 제외)을 [storyId] 로 옮기고, 하나라도 옮겼으면 그 스토리
  /// lastPostedAt = now. 닫힌 스토리도 받는다(R23) — 상태 · endedAt 은 그대로. 없는 스토리면 notFound.
  Future<Result<void>> moveEntries(List<String> ids, String storyId);

  /// 같은 날 기록 자동 묶기(스펙 2026-12-16). 한 트랜잭션: 이름이 [title] 인 열린 자동 스토리
  /// (`autoCreated`, 시작 = 묶는 기록 중 가장 이른 occurredAt, lastPostedAt = now)를 만들고
  /// [entryIds](휴지통 제외)를 그리로 옮긴다. 옮길 기록이 둘 미만이면 아무것도 바꾸지 않고 notFound.
  Future<Result<StoryBundle>> bundleEntries({
    required String title,
    required List<String> entryIds,
  });

  /// [bundleEntries] 되돌리기. 한 트랜잭션: 아직 그 자동 스토리에 있는 기록을 옮기기 전 스토리로
  /// (그 스토리가 지워졌으면 '일상') 돌리고, 자동 스토리를 가리키는 기록(휴지통 포함)이 없으면 지운다.
  Future<Result<void>> unbundleEntries(StoryBundle bundle);

  /// [from] ~ [to](양 끝 포함)에 든 [storyId] 의 기록(휴지통 제외), 최신순.
  /// 지난 기간 스토리를 만들 때 '일상' 기록을 제안하는 데 쓴다.
  Future<List<DiaryEntry>> entriesBetween(
    DateTime from,
    DateTime to, {
    required String storyId,
  });

  /// [from] ~ [to](양 끝 포함)에 든 좌표(lat · lng)가 있는 기록(휴지통 제외, 모든 스토리),
  /// occurredAt 오름차순, 최대 [limit]개. 좌표 거르기는 SQL 에서 해 [limit] 을 좌표 있는 기록에만 쓴다.
  /// 지도의 일기 핀이 쓴다.
  Future<List<DiaryEntry>> locatedEntriesBetween(
    DateTime from,
    DateTime to, {
    int limit = 1000,
  });

  /// [from] ~ [to](양 끝 포함)에 든 기록(휴지통 제외, 모든 스토리), occurredAt 오름차순, 최대 [limit]개.
  /// [query] 본문 포함 일치(대소문자 무시) · [tag] `TagName.searchKey` 로 다듬은 이름 일치 ·
  /// [place] trim 한 장소 이름 일치 · [storyId] 그 스토리만. null 이면 조건 없음.
  Future<List<DiaryEntry>> searchEntries({
    required DateTime from,
    required DateTime to,
    String? query,
    String? tag,
    String? place,
    String? storyId,
    int limit = 50,
  });

  /// updatedAt 이 [since] 보다 뒤인 기록(휴지통 제외, 모든 스토리 — 새로 쓴 것도 createdAt =
  /// updatedAt 이라 든다), updatedAt 오름차순, 최대 [limit]개. 일기 자동 기억이 쓴다.
  Future<List<DiaryEntry>> entriesChangedSince(
    DateTime since, {
    required int limit,
  });

  // 휴지통

  /// deletedAt = now. updatedAt 은 그대로. 이미 휴지통이면 처음 deletedAt 을 유지한다.
  Future<Result<void>> trashEntry(String id);

  /// deletedAt = null. updatedAt 은 그대로. 영구 삭제됐으면 notFound.
  /// 원래 스토리가 삭제됐으면 [deleteStory] 가 이미 storyId 를 'daily' 로 옮겨 두었다.
  Future<Result<DiaryEntry>> restoreEntry(String id);

  /// 휴지통 기록, deletedAt 내림차순.
  Stream<List<DiaryEntry>> watchTrash();

  /// 영구 삭제. 한 트랜잭션: entries delete(→ media · entry_tags 연쇄) + 쓰는 기록 없는 tags · places 정리
  /// + 지워진 미디어를 표지로 둔 스토리의 coverMediaId = null. 지워진 파일의 상대 경로(path · thumbPath)를 돌려준다.
  /// 휴지통에 있는 기록만 지운다(없는 id · 살아 있는 기록은 건너뛴다). 파일은 건드리지 않는다.
  Future<Result<List<String>>> purgeEntries(List<String> ids);

  /// deletedAt <= [deletedBefore] 인 휴지통 기록을 영구 삭제한다.
  Future<Result<List<String>>> purgeTrashedBefore(DateTime deletedBefore);

  /// 휴지통 비우기.
  Future<Result<List<String>>> purgeAllTrash();

  /// DB 가 아는 모든 미디어 경로(휴지통 포함). 고아 청소용.
  Future<Set<String>> allMediaPaths();

  // 장소 지연 채우기

  /// 좌표는 있고 장소(placeId)가 없는 기록(휴지통 제외), 오래된 것부터.
  /// 오프라인으로 저장한 기록의 이름을 나중에 채우는 데 쓴다.
  Future<List<DiaryEntry>> entriesMissingPlaceName();

  /// [name] 을 trim 해 같은 이름의 `places` 행을 재사용(없으면 생성)하고 기록에 붙인다.
  /// updatedAt 은 그대로. 이미 장소가 있거나 [name] 이 비면 아무것도 하지 않는다.
  /// 없는 기록은 notFound.
  ///
  /// 기록이 이름 없는 장소 묶음에 들어 있으면 그 묶음 이름도 [name] 으로 채우고, 같은 묶음의 이름 없는
  /// 기록에도 붙인다. 묶음에 이미 이름이 있으면 기록에는 묶음 이름을 붙인다. [address] 는 기록에
  /// 자세한 주소가 없을 때만 채운다.
  Future<Result<void>> fillPlaceName(
    String entryId,
    String name, {
    String? address,
  });

  // 장소 묶음(스펙 2026-12-17)
  //
  // createEntry · updateEntry 가 좌표 있는 기록을 반경(`SpotRule.radiusM`) 안 가장 가까운 장소에 붙이고
  // (없으면 만든다), 좌표 없이 이름만 있으면 다듬은 이름이 같은 장소에 붙인다. 묶인 기록의 보여 주는
  // 장소 이름은 묶음 이름이다. 고칠 때 위치(좌표 · 이름)가 그대로면 묶음도 그대로 둔다 — 사용자가
  // [assignSpot] 으로 옮기거나 뗀 것을 지키기 위해서다.

  /// 모든 장소, 만든 순.
  Future<List<Spot>> spots();

  /// 그 장소. 이름을 바꾸면 다시 내보낸다. 없으면(지워짐) null.
  Stream<Spot?> watchSpot(String spotId);

  /// [from] ~ [to](양 끝 포함, null 이면 그쪽 끝 없음)에 휴지통 아닌 기록이 하나 이상인 장소와 그 기간의
  /// 기록 수 · 처음 · 마지막 시각. 기록 수 내림차순 → 마지막 기록 최신순. 상위 [limit] 개(null 이면 전부).
  Future<List<SpotSummary>> spotSummaries({
    DateTime? from,
    DateTime? to,
    int? limit,
  });

  /// 그 장소의 기록(휴지통 제외), occurredAt 내림차순.
  Stream<List<DiaryEntry>> watchSpotEntries(String spotId);

  /// 이름을 바꾸고 묶인 기록(휴지통 포함)의 보여 주는 장소 이름도 바꾼다. trim 해 비면
  /// `emptySpotName`, 없는 장소면 notFound. updatedAt 은 그대로.
  Future<Result<Spot>> renameSpot(String spotId, String name);

  /// 기록을 [spotId] 장소로 옮긴다(null 이면 묶음에서 뗀다 — 장소 이름 · 좌표는 그대로).
  /// 옮기면 기록의 장소 이름은 그 장소 이름(있으면)이 된다. 기록이 하나도 남지 않은 장소는 지운다.
  /// 휴지통 · 없는 기록, 없는 장소는 notFound. updatedAt 은 그대로.
  Future<Result<void>> assignSpot(String entryId, String? spotId);

  /// 좌표가 있고 장소 묶음이 없는 기록(휴지통 포함)을 오래된 것부터 묶는다(업그레이드 뒤 한 번).
  /// 이미 묶인 기록은 건드리지 않으므로 다시 불러도 결과가 같다. 묶은 기록 수.
  Future<int> backfillSpots();

  // 모아보기 · 추천 · 검색

  /// 쓰는 기록(휴지통 제외)이 1 이상인 태그만. [query] 는 `TagName.searchKey`
  /// (normalize 와 같은 규칙, 길이 검사 없음)로 다듬은 뒤 포함 일치. 비면 전체. 정렬: count 내림차순 → lastUsedAt(쓰는
  /// 기록의 최대 occurredAt) 내림차순 → name 오름차순. 상위 [limit] 개.
  /// entries · entry_tags · tags · places 가 바뀌면 다시 내보낸다.
  Stream<List<NamedCount>> watchTagCounts({String query = '', int limit = 20});

  /// [watchTagCounts] 와 같되 장소. [query] 는 trim 후 포함 일치(ASCII 대소문자 무시).
  Stream<List<NamedCount>> watchPlaceCounts({
    String query = '',
    int limit = 20,
  });

  /// 스토리 제목 포함 일치(대소문자 무시) + 휴지통 제외 기록 수. 기본 스토리는
  /// title 이 '' 이므로 [dailyTitle] 로 찾는다. 정렬은 `StoryOrder`(열린 것 → 보관함).
  Stream<List<({Story story, int count})>> watchStoryMatches(
    String query, {
    required String dailyTitle,
  });

  /// 사진 · 영상 개수와 바이트 합(휴지통 포함). 휴지통 몫은 trashBytes 로 따로.
  Future<DiaryUsage> usage();
}
