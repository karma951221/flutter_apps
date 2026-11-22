import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/safety/entity/report_reason.dart';
import '../../../domain/safety/entity/report_target.dart';
import '../../../domain/safety/policy/report_policy.dart';
import '../../common/failure_message.dart';
import '../cubit/report_cubit.dart';
import '../cubit/report_state.dart';

/// 공용 신고 시트(design.md §3) — 사유 6개 + 상세(기타면 필수). 보내면
/// "신고를 받았어요" 스낵바를 띄우고 true 를 돌려준다. 닫으면 false.
Future<bool> showReportSheet(BuildContext context, ReportTarget target) async {
  final sent = await showAppSheet<bool>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => getIt<ReportCubit>(param1: target),
      child: const ReportSheet(),
    ),
  );
  if (sent == true && context.mounted) {
    AppSnackBar.success(context, message: ReportSheet.sentMessage);
  }
  return sent ?? false;
}

/// 사유 문구.
String reportReasonLabel(ReportReason reason) => switch (reason) {
  ReportReason.spam => '스팸 · 광고',
  ReportReason.harassment => '욕설 · 괴롭힘',
  ReportReason.sexual => '성적인 내용',
  ReportReason.scam => '사기 · 돈 요구',
  ReportReason.minor => '미성년자 보호',
  ReportReason.other => '기타',
};

/// 시트 본문. [ReportCubit] 을 위에서 받는다.
class ReportSheet extends StatefulWidget {
  const ReportSheet({super.key});

  static const sentMessage = '신고를 받았어요';

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _detail = TextEditingController();

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  static bool _isDetailError(Failure failure) => switch (failure) {
    ValidationFailure(field: 'detail') => true,
    _ => false,
  };

  void _onState(BuildContext context, ReportState state) {
    switch (state) {
      case ReportState(status: ReportStatus.sent):
        Navigator.of(context).pop(true);
      case ReportState(failure: final failure?) when !_isDetailError(failure):
        showFailureSnackBar(context, failure);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ReportCubit, ReportState>(
    listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
    listener: _onState,
    builder: (context, state) {
      final cubit = context.read<ReportCubit>();
      final failure = state.failure;
      final busy = state.status != ReportStatus.editing;
      return AppSheetScaffold(
        title: '신고하기',
        description: '모닥지기와 운영진이 살펴볼게요. 신고한 사람은 알리지 않아요.',
        primaryAction: AppButton.primary(
          key: const Key('report-submit'),
          label: '신고 보내기',
          isLoading: state.status == ReportStatus.submitting,
          onPressed: state.canSubmit ? () => cubit.submit(_detail.text) : null,
        ),
        children: [
          for (final reason in ReportReason.values)
            AppSelectTile(
              key: Key('report-reason-${reason.wire}'),
              title: Text(reportReasonLabel(reason)),
              selected: state.reason == reason,
              enabled: !busy,
              onTap: () => cubit.selectReason(reason),
            ),
          Padding(
            padding: AppSheetScaffold.contentPadding,
            child: TextField(
              key: const Key('report-detail'),
              controller: _detail,
              enabled: !busy,
              minLines: 2,
              maxLines: 4,
              maxLength: ReportPolicy.detailMax,
              onChanged: (_) => cubit.clearFailure(),
              decoration: InputDecoration(
                labelText: state.reason == ReportReason.other
                    ? '무슨 일인지 적어 주세요'
                    : '더 알려 줄 것(선택)',
                alignLabelWithHint: true,
                errorText: failure != null && _isDetailError(failure)
                    ? failureMessage(context, failure)
                    : null,
              ),
            ),
          ),
        ],
      );
    },
  );
}
