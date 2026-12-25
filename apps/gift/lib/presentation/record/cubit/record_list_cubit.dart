import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/record/entity/direction.dart';
import '../../../domain/record/entity/record_entry.dart';
import '../../../domain/record/entity/record_type.dart';
import '../../../domain/record/usecase/record_use_case.dart';
import '../../common/loadable.dart';

part 'record_list_cubit.freezed.dart';

@freezed
class RecordListState with _$RecordListState {
  @override
  final Loadable<List<RecordEntry>> entries;

  /// 필터에 보일 유형. 숨긴 유형도 옛 기록을 찾을 수 있게 넣는다.
  @override
  final List<RecordType> types;
  @override
  final Direction? direction;
  @override
  final String? typeId;

  const RecordListState({
    this.entries = const Loading(),
    this.types = const [],
    this.direction,
    this.typeId,
  });

  bool get isFiltered => direction != null || typeId != null;
}

class RecordListCubit extends Cubit<RecordListState>
    with StreamSubscriptions<RecordListState> {
  RecordListCubit(this._records) : super(const RecordListState()) {
    _listen();
  }

  final RecordUseCase _records;

  void _listen() {
    listenTo(
      _records.watchEntries(direction: state.direction, typeId: state.typeId),
      (r) => emit(state.copyWith(entries: nextLoadable(state.entries, r))),
    );
    listenTo(_records.watchTypes(), (r) {
      final types = nextLoadable(Loaded(state.types), r).valueOrNull!;
      emit(state.copyWith(types: types));
      // 고른 유형이 지워지면 아무것도 안 보이는 필터가 남는다.
      final typeId = state.typeId;
      if (typeId != null && types.every((t) => t.id != typeId)) {
        filterByType(null);
      }
    });
  }

  Future<void> retry() => _restart(state.copyWith(entries: const Loading()));

  Future<void> filterByDirection(Direction? direction) =>
      _restart(state.copyWith(direction: direction));

  Future<void> filterByType(String? typeId) =>
      _restart(state.copyWith(typeId: typeId));

  Future<void> _restart(RecordListState next) async {
    emit(next);
    await cancelSubscriptions();
    if (!isClosed) _listen();
  }
}
