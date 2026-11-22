import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/event/usecase/event_use_case.dart';
import '../../../domain/group/entity/group.dart';
import '../../../domain/group/usecase/group_use_case.dart';
import 'home_state.dart';

/// 내 모닥 — 내가 앉은 모닥과, 꺼지지 않은 내 모닥들의 다가오는 불을 모은다.
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._groups, this._events) : super(const HomeState.loading());

  final GroupUseCase _groups;
  final EventUseCase _events;

  /// 늦게 끝난 지난 읽기가 새 결과를 덮지 않게 차례를 센다(다시 보일 때 읽기 · 당겨서 새로 고침).
  int _generation = 0;

  /// 처음 읽기 — 로딩부터 보인다.
  Future<void> load() async {
    emit(const HomeState.loading());
    await _fetch();
  }

  /// 당겨서 새로 고침 — 지금 목록을 둔 채 다시 읽는다. 실패하면 이미 보이는 목록은 그대로 둔다.
  Future<Failure?> refresh() async {
    if (state is! HomeLoaded) {
      await load();
      return null;
    }
    return _fetch(keepOnFailure: true);
  }

  Future<Failure?> _fetch({bool keepOnFailure = false}) async {
    final generation = ++_generation;
    final result = await _groups.myGroups();
    if (isClosed || generation != _generation) return null;
    switch (result) {
      case Err(:final failure):
        if (!keepOnFailure) emit(HomeState.failed(failure));
        return failure;
      case Ok(value: final groups):
        final events = await _upcoming(groups);
        if (isClosed || generation != _generation) return null;
        emit(HomeState.loaded(groups: groups, events: events));
        return null;
    }
  }

  /// 불 읽기가 실패한 모닥은 건너뛴다 — 불 하나 때문에 내 모닥 목록을 잃지 않게.
  Future<List<HomeEvent>> _upcoming(List<Group> groups) async {
    final open = [
      for (final g in groups)
        if (!g.isClosed) g,
    ];
    final results = await Future.wait(open.map((g) => _events.upcoming(g.id)));
    final all = <HomeEvent>[
      for (final (i, result) in results.indexed)
        if (result case Ok(value: final list))
          for (final event in list)
            if (!event.isCanceled)
              HomeEvent(event: event, groupName: open[i].name),
    ]..sort((a, b) => a.event.startsAt.compareTo(b.event.startsAt));
    return all.take(HomeState.eventsMax).toList();
  }
}
