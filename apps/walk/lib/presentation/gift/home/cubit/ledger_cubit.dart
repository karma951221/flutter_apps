import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/gift/ledger/entity/ledger.dart';
import '../../../../domain/gift/ledger/usecase/ledger_use_case.dart';
import '../../common/loadable.dart';

/// 장부 전체를 지켜본다. 합계와 묶음은 화면이 스냅샷에서 계산한다.
class LedgerCubit extends Cubit<Loadable<Ledger>>
    with StreamSubscriptions<Loadable<Ledger>> {
  LedgerCubit(this._ledger) : super(const Loading()) {
    _listen();
  }

  final LedgerUseCase _ledger;

  void _listen() =>
      listenTo(_ledger.watch(), (result) => emit(nextLoadable(state, result)));

  void retry() {
    cancelSubscriptions();
    emit(const Loading());
    _listen();
  }

  /// [shownNames] 는 기본 유형의 지금 언어 이름.
  Future<Result<void>> renameType(
    String id,
    String name, {
    required List<String> shownNames,
  }) => _ledger.renameType(id, name, shownNames: shownNames);

  Future<Result<void>> deleteType(String id) => _ledger.deleteType(id);
}
