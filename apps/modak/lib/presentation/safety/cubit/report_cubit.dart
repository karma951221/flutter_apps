import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/safety/entity/report_reason.dart';
import '../../../domain/safety/entity/report_target.dart';
import '../../../domain/safety/policy/report_policy.dart';
import '../../../domain/safety/usecase/safety_use_case.dart';
import 'report_state.dart';

/// 신고 보내기 — 사유를 고르고, 상세를 [ReportPolicy] 로 먼저 확인한 뒤 보낸다.
@injectable
class ReportCubit extends Cubit<ReportState> {
  ReportCubit(this._safety, @factoryParam this.target)
    : super(const ReportState());

  final SafetyUseCase _safety;
  final ReportTarget target;

  void selectReason(ReportReason reason) {
    if (state.status != ReportStatus.editing) return;
    emit(ReportState(reason: reason));
  }

  void clearFailure() {
    if (state.failure != null) emit(state.copyWith(failure: null));
  }

  Future<void> submit(String detail) async {
    final reason = state.reason;
    if (reason == null || !state.canSubmit) return;
    if (ReportPolicy.normalizeDetail(reason, detail) case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
      return;
    }
    emit(state.copyWith(status: ReportStatus.submitting, failure: null));
    final result = await _safety.report(target, reason, detail: detail);
    if (isClosed) return;
    emit(switch (result) {
      Ok() => state.copyWith(status: ReportStatus.sent),
      Err(:final failure) => state.copyWith(
        status: ReportStatus.editing,
        failure: failure,
      ),
    });
  }
}
