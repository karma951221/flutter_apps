import 'package:core/core.dart';

import '../../common/entity/image_draft.dart';
import '../entity/group.dart';
import '../entity/group_draft.dart';
import '../entity/group_member.dart';
import '../entity/group_search_query.dart';

/// 모닥(groups plan "도메인"). 서버 거부는 `FailureCode.group*` · `modakProfileRequired` ·
/// `forbiddenOrDeleted`(42501) 로 온다.
abstract interface class GroupRepository {
  /// 최신순(`created_at desc, id desc`) 한 페이지. 닫힌 모닥 · 모닥지기 없는 모닥은 빠진다.
  /// [cursor] 는 앞 페이지의 [CursorPage.nextCursor]. 로그인 없이 된다.
  Future<Result<CursorPage<Group>>> search(
    GroupSearchQuery query, {
    String? cursor,
    int limit = 20,
  });

  /// 내가 멤버인 모닥 — 닫힌 모닥도 포함, 최신순.
  Future<Result<List<Group>>> myGroups();

  /// 없거나 볼 수 없으면 [FailureCode.targetNotFound].
  Future<Result<Group>> fetch(String groupId);

  /// 만든 모닥 id.
  Future<Result<String>> create(GroupDraft draft);

  /// 모닥지기만. [coverPath] 는 그대로 저장된다 — null 이면 대표사진을 지운다.
  /// 서버가 대표사진을 덮어쓰므로 필수 인자다 — 바꾸지 않을 때는 지금 [Group.coverPath] 를 넘긴다.
  Future<Result<void>> update(
    String groupId,
    GroupDraft draft, {
    required String? coverPath,
  });

  Future<Result<void>> close(String groupId);

  /// 대표사진을 `modak-group-covers/{groupId}/{임의 이름}.{확장자}` 에 올리고 그 경로를 돌려준다.
  /// 모닥지기만 된다(Storage 정책). 저장(`update`)은 하지 않는다.
  Future<Result<String>> uploadCover(String groupId, ImageDraft image);

  /// 올린 대표사진 파일을 지운다. 실패는 삼킨다 — 정리용이라 저장 흐름을 되돌리지 않는다.
  Future<void> removeCover(String path);

  /// 이미 멤버면 아무것도 하지 않고 Ok.
  Future<Result<void>> join(String groupId);

  Future<Result<void>> leave(String groupId);

  Future<Result<void>> kick(String groupId, String userId);

  /// 모닥지기가 먼저, 그다음 들어온 순.
  Future<Result<List<GroupMember>>> members(String groupId);
}
