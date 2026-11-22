import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/data/common/modak_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  FailureCode? codeFor(Object error) => ModakErrorMapper.map(error).failureCode;

  group('P0001 · 22023 message 코드', () {
    const cases = {
      'profile_required': FailureCode.modakProfileRequired,
      'group_full': FailureCode.groupFull,
      'group_closed': FailureCode.groupClosed,
      'banned': FailureCode.groupBanned,
      'approval_required': FailureCode.groupApprovalRequired,
      'owner_cannot_leave': FailureCode.groupOwnerCannotLeave,
      'limit_below_members': FailureCode.groupLimitBelowMembers,
      'not_member': FailureCode.groupNotMember,
      'cannot_kick_self': FailureCode.kickSelfNotAllowed,
      'event_full': FailureCode.eventFull,
      'event_started': FailureCode.eventStarted,
      'event_canceled': FailureCode.eventCanceled,
      'starts_in_past': FailureCode.eventStartsInPast,
      'cannot_report_self': FailureCode.reportSelfNotAllowed,
      'not_found': FailureCode.targetNotFound,
    };
    for (final entry in cases.entries) {
      test('${entry.key} → ${entry.value.name}', () {
        expect(
          codeFor(PostgrestException(message: entry.key, code: 'P0001')),
          entry.value,
        );
      });
    }

    test('22023 invalid_interest → interestInvalid', () {
      expect(
        codeFor(
          const PostgrestException(message: 'invalid_interest', code: '22023'),
        ),
        FailureCode.interestInvalid,
      );
    });

    test('22023 invalid_member_limit → groupMemberLimitInvalid', () {
      expect(
        codeFor(
          const PostgrestException(
            message: 'invalid_member_limit',
            code: '22023',
          ),
        ),
        FailureCode.groupMemberLimitInvalid,
      );
    });

    test('22023 invalid_cover_path → constraintViolation', () {
      expect(
        codeFor(
          const PostgrestException(
            message: 'invalid_cover_path',
            code: '22023',
          ),
        ),
        FailureCode.constraintViolation,
      );
    });

    test(
      '종류별 Failure — banned · not_member 는 forbidden, group_full 은 validation',
      () {
        expect(
          ModakErrorMapper.map(
            const PostgrestException(message: 'banned', code: 'P0001'),
          ),
          isA<ForbiddenFailure>(),
        );
        expect(
          ModakErrorMapper.map(
            const PostgrestException(message: 'not_member', code: 'P0001'),
          ),
          isA<ForbiddenFailure>(),
        );
        expect(
          ModakErrorMapper.map(
            const PostgrestException(message: 'group_full', code: 'P0001'),
          ),
          isA<ValidationFailure>(),
        );
      },
    );
  });

  test('42501 은 core 규칙대로 forbiddenOrDeleted', () {
    expect(
      codeFor(const PostgrestException(message: 'not allowed', code: '42501')),
      FailureCode.forbiddenOrDeleted,
    );
  });

  test('23505 는 duplicateValue, 닉네임이면 nicknameTaken', () {
    expect(
      codeFor(
        const PostgrestException(
          message: 'duplicate key value violates unique constraint "x"',
          code: '23505',
        ),
      ),
      FailureCode.duplicateValue,
    );
    expect(
      codeFor(
        const PostgrestException(
          message: 'duplicate key',
          code: '23505',
          details: 'Key (lower(nickname))=(abc) already exists.',
        ),
      ),
      FailureCode.nicknameTaken,
    );
  });

  test('GoTrue 가 감싼 닉네임 중복도 nicknameTaken', () {
    expect(
      codeFor(
        const AuthException(
          'duplicate key value violates unique constraint on nickname',
          statusCode: '500',
        ),
      ),
      FailureCode.nicknameTaken,
    );
  });

  test('틀린 자격은 invalidCredentials', () {
    expect(
      codeFor(
        const AuthException(
          'Invalid login credentials',
          statusCode: '400',
          code: 'invalid_credentials',
        ),
      ),
      FailureCode.invalidCredentials,
    );
  });

  test('시간 초과는 네트워크 실패', () {
    expect(codeFor(TimeoutException('t')), FailureCode.networkUnavailable);
  });

  test('이미 Failure 면 그대로', () {
    const failure = Failure.validation(failureCode: FailureCode.groupFull);
    expect(ModakErrorMapper.map(failure), same(failure));
  });
}
