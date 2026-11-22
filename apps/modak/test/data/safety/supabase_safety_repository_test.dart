import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:modak/data/safety/supabase_safety_repository.dart';
import 'package:modak/domain/safety/entity/report_reason.dart';
import 'package:modak/domain/safety/entity/report_target.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/fakes.dart';
import '../../support/mocks.dart';

void main() {
  late MockSafetyGateway gateway;
  late SupabaseSafetyRepository repository;

  setUp(() {
    gateway = MockSafetyGateway();
    repository = SupabaseSafetyRepository(gateway);
    when(() => gateway.currentUserId).thenReturn('me');
  });

  group('report', () {
    setUp(() {
      when(() => gateway.insertReport(any())).thenAnswer((_) async {});
    });

    test('대상 종류마다 target_type 을 넣는다', () async {
      final targets = {
        ReportTarget.group('g1'): 'group',
        ReportTarget.message('m1'): 'message',
        ReportTarget.user('u1'): 'user',
        ReportTarget.event('e1'): 'event',
      };
      for (final entry in targets.entries) {
        await repository.report(entry.key, ReportReason.spam);
      }

      final rows = verify(
        () => gateway.insertReport(captureAny()),
      ).captured.cast<Map<String, dynamic>>();
      expect(rows.map((r) => r['target_type']), [
        'group',
        'message',
        'user',
        'event',
      ]);
      expect(rows.first, {
        'target_type': 'group',
        'target_id': 'g1',
        'reason': 'spam',
        'detail': null,
      });
    });

    test('같은 대상을 다시 신고하면(23505) Ok', () async {
      when(() => gateway.insertReport(any())).thenThrow(
        const PostgrestException(
          message:
              'duplicate key value violates unique constraint '
              '"modak_reports_reporter_id_target_type_target_id_key"',
          code: '23505',
        ),
      );

      expect(
        await repository.report(
          const ReportTarget.user('u1'),
          ReportReason.harassment,
        ),
        isA<Ok<void>>(),
      );
    });

    test('자기 신고는 reportSelfNotAllowed, 비멤버는 groupNotMember', () async {
      when(() => gateway.insertReport(any())).thenThrow(
        const PostgrestException(message: 'cannot_report_self', code: 'P0001'),
      );
      expect(
        codeOf(
          await repository.report(
            const ReportTarget.user('me'),
            ReportReason.spam,
          ),
        ),
        FailureCode.reportSelfNotAllowed,
      );

      when(() => gateway.insertReport(any())).thenThrow(
        const PostgrestException(message: 'not_member', code: 'P0001'),
      );
      expect(
        codeOf(
          await repository.report(
            const ReportTarget.message('m1'),
            ReportReason.spam,
          ),
        ),
        FailureCode.groupNotMember,
      );
    });
  });

  group('block', () {
    test('blocked_id 만 넣는다', () async {
      when(() => gateway.insertBlock('u2')).thenAnswer((_) async {});

      expect(await repository.block('u2'), isA<Ok<void>>());
      verify(() => gateway.insertBlock('u2')).called(1);
    });

    test('이미 차단했으면(blocks_pkey) Ok', () async {
      when(() => gateway.insertBlock(any())).thenThrow(
        const PostgrestException(
          message:
              'duplicate key value violates unique constraint "blocks_pkey"',
          code: '23505',
        ),
      );

      expect(await repository.block('u2'), isA<Ok<void>>());
    });
  });

  test('unblock 은 내 id 로 지운다, 로그인 안 했으면 authenticationRequired', () async {
    when(
      () => gateway.deleteBlock(blockerId: 'me', blockedId: 'u2'),
    ).thenAnswer((_) async {});

    expect(await repository.unblock('u2'), isA<Ok<void>>());

    when(() => gateway.currentUserId).thenReturn(null);
    expect(
      codeOf(await repository.unblock('u2')),
      FailureCode.authenticationRequired,
    );
  });

  test('blockedUserIds', () async {
    when(
      () => gateway.fetchBlockedIds('me'),
    ).thenAnswer((_) async => ['u2', 'u3']);

    expect(valueOf(await repository.blockedUserIds()), {'u2', 'u3'});

    when(() => gateway.currentUserId).thenReturn(null);
    expect(valueOf(await repository.blockedUserIds()), isEmpty);
  });
}
