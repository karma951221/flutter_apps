import 'package:core/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 모닥 서버 오류 → 앱 [Failure](아키텍처 규칙 ④). 모닥 RPC 는
/// `raise exception using errcode = 'P0001', message = '<code>'` 로 거부 사유를 보낸다
/// (groups plan "스키마 · RPC") — message 가 아래 표에 있으면 그 코드로, 아니면 core
/// [SupabaseErrorMapper] 의 일반 규칙(42501 · 23505 · 네트워크 …)으로 바꾼다. 22023
/// (`invalid_interest` · `invalid_cover_path` · `invalid_member_limit`)도 message 로 고른다. 모닥지기 · 연 사람 전용
/// 동작의 거부는 42501 → [FailureCode.forbiddenOrDeleted].
abstract final class ModakErrorMapper {
  static Failure map(Object error) {
    if (error is Failure) return error;
    if (error is PostgrestException) {
      final known = _byMessage(error.message);
      if (known != null) return known;
      if (_isNicknameDuplicate(
        error.code,
        '${error.message} ${error.details}',
      )) {
        return nicknameTaken;
      }
    }
    if (error is AuthException &&
        _isNicknameDuplicate(error.code, error.message)) {
      return nicknameTaken;
    }
    return SupabaseErrorMapper.map(error);
  }

  static const nicknameTaken = Failure.validation(
    message: '이미 사용 중인 닉네임입니다',
    field: 'nickname',
    failureCode: FailureCode.nicknameTaken,
  );

  /// 서버 message 코드 → Failure. 서버의 raise 문과 같아야 한다.
  static const _messages = <String, Failure>{
    // 없는 모닥 · 불 지피기 · 신고 대상.
    'not_found': Failure.notFound(
      message: '대상을 찾을 수 없습니다',
      failureCode: FailureCode.targetNotFound,
    ),
    // 22023 — 대표사진 경로가 `{group_id}/<파일 이름>` 꼴이 아니다(`..` 포함). 앱이 경로를 만들므로 사용자
    // 입력 문제가 아니라 일반 제약 위반으로 안내한다.
    'invalid_cover_path': Failure.validation(
      message: '대표사진 경로가 올바르지 않습니다',
      field: 'coverPath',
      failureCode: FailureCode.constraintViolation,
    ),
    // 22023 — 정원이 비었다(null). 앱 규칙(GroupInputPolicy)이 먼저 막지만 서버도 거부한다.
    'invalid_member_limit': Failure.validation(
      message: '정원을 정해 주세요',
      field: 'memberLimit',
      failureCode: FailureCode.groupMemberLimitInvalid,
    ),
    'profile_required': Failure.forbidden(
      message: '모닥을 쓰려면 내 정보를 먼저 저장해 주세요',
      failureCode: FailureCode.modakProfileRequired,
    ),
    'invalid_interest': Failure.validation(
      message: '없는 관심사입니다',
      field: 'interests',
      failureCode: FailureCode.interestInvalid,
    ),
    'group_full': Failure.validation(
      message: '자리가 다 찼습니다',
      failureCode: FailureCode.groupFull,
    ),
    'group_closed': Failure.validation(
      message: '닫힌 모닥입니다',
      failureCode: FailureCode.groupClosed,
    ),
    // 내보내졌다는 사실을 드러내지 않는다(groups 결정 9 와 같은 방향).
    'banned': Failure.forbidden(
      message: '이 모닥에는 들어갈 수 없습니다',
      failureCode: FailureCode.groupBanned,
    ),
    'approval_required': Failure.forbidden(
      message: '승인이 필요한 모닥입니다',
      failureCode: FailureCode.groupApprovalRequired,
    ),
    'owner_cannot_leave': Failure.validation(
      message: '모닥지기는 나갈 수 없습니다',
      failureCode: FailureCode.groupOwnerCannotLeave,
    ),
    'limit_below_members': Failure.validation(
      message: '정원을 지금 인원보다 적게 줄일 수 없습니다',
      field: 'memberLimit',
      failureCode: FailureCode.groupLimitBelowMembers,
    ),
    'not_member': Failure.forbidden(
      message: '모닥 멤버만 할 수 있습니다',
      failureCode: FailureCode.groupNotMember,
    ),
    'cannot_kick_self': Failure.validation(
      message: '자기 자신은 내보낼 수 없습니다',
      failureCode: FailureCode.kickSelfNotAllowed,
    ),
    'event_full': Failure.validation(
      message: '자리가 다 찼습니다',
      failureCode: FailureCode.eventFull,
    ),
    'event_started': Failure.validation(
      message: '이미 시작한 불입니다',
      failureCode: FailureCode.eventStarted,
    ),
    'event_canceled': Failure.validation(
      message: '꺼진 불입니다',
      failureCode: FailureCode.eventCanceled,
    ),
    'starts_in_past': Failure.validation(
      message: '이미 지난 시각입니다',
      field: 'startsAt',
      failureCode: FailureCode.eventStartsInPast,
    ),
    'cannot_report_self': Failure.validation(
      message: '자기 자신은 신고할 수 없습니다',
      failureCode: FailureCode.reportSelfNotAllowed,
    ),
  };

  static Failure? _byMessage(String message) => _messages[message.trim()];

  /// 닉네임 유일 위반 — 23505 이면서 문구에 nickname 이 있다. GoTrue 가 트리거 오류를
  /// 감싸 돌려줄 때는 코드가 없어 문구만 본다(core 는 제약 이름이 그대로 올 때만 잡는다).
  static bool _isNicknameDuplicate(String? code, String raw) {
    final text = raw.toLowerCase();
    if (!text.contains('nickname')) return false;
    return code == '23505' ||
        text.contains('23505') ||
        text.contains('duplicate') ||
        text.contains('unique');
  }
}
