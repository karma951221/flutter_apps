import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/auth/usecase/auth_use_case.dart';
import '../../../domain/event/entity/modak_event.dart';
import '../../../domain/event/usecase/event_use_case.dart';
import '../../../domain/group/entity/group.dart';
import '../../../domain/group/usecase/group_use_case.dart';
import 'group_detail_state.dart';

/// 모닥 상세 — 모닥과 (멤버면) 다가오는 불을 읽고, 곁에 앉기 · 자리 뜨기 · 모닥 끄기를 보낸다.
/// 로그인 없이도 읽는다(anon 둘러보기).
@injectable
class GroupDetailCubit extends Cubit<GroupDetailState> {
  GroupDetailCubit(this._groups, this._events, this._auth)
    : super(const GroupDetailState.loading());

  final GroupUseCase _groups;
  final EventUseCase _events;
  final AuthUseCase _auth;

  late String _groupId;

  /// 늦게 끝난 지난 읽기가 새 결과를 덮지 않게 차례를 센다(다시 보일 때 읽기와 곁에 앉기 뒤
  /// 읽기가 겹칠 수 있다).
  int _generation = 0;

  Future<void> load(String groupId) async {
    _groupId = groupId;
    emit(const GroupDetailState.loading());
    final failure = await _fetch();
    if (failure != null && !isClosed) emit(GroupDetailState.failed(failure));
  }

  /// 다시 읽는다. 실패를 돌려준다(보이는 본문은 그대로 둔다).
  Future<Failure?> refresh() => _fetch();

  /// 곁에 앉기. 성공하면 멤버 화면으로 다시 읽는다. 자리가 찼다는 실패면 인원도 다시 읽는다.
  Future<Failure?> join() => _act(GroupDetailAction.join, () async {
    final result = await _groups.join(_groupId);
    if (result case Err(:final failure)) {
      if (failure.failureCode == FailureCode.groupFull) await _fetch();
      return failure;
    }
    return _fetch();
  });

  /// 자리 뜨기. 성공하면 null — 화면이 닫힌다(그때까지 버튼은 잠가 둔다).
  Future<Failure?> leave() => _act(
    GroupDetailAction.leave,
    () async => failureOf(await _groups.leave(_groupId)),
    keepBusyOnSuccess: true,
  );

  /// 모닥 끄기. 성공하면 다시 읽어 꺼진 모닥(읽기 전용)으로 보인다.
  Future<Failure?> closeGroup() => _act(GroupDetailAction.close, () async {
    final result = await _groups.close(_groupId);
    if (result case Err(:final failure)) return failure;
    return _fetch();
  });

  Future<Failure?> _act(
    GroupDetailAction action,
    Future<Failure?> Function() run, {
    bool keepBusyOnSuccess = false,
  }) async {
    final current = state;
    if (current is! GroupDetailLoaded ||
        current.busy != null ||
        current.isGuest) {
      return null;
    }
    emit(current.copyWith(busy: action));
    final failure = await run();
    if (isClosed) return failure;
    if (failure != null || !keepBusyOnSuccess) {
      if (state case final GroupDetailLoaded now) {
        emit(now.copyWith(busy: null));
      }
    }
    return failure;
  }

  /// 모닥을 (멤버면 불도) 읽어 본문으로 낸다. 실패면 내지 않고 돌려준다.
  Future<Failure?> _fetch() async {
    final generation = ++_generation;
    final result = await _groups.fetch(_groupId);
    if (isClosed || generation != _generation) return null;
    switch (result) {
      case Err(:final failure):
        return failure;
      case Ok(value: final group):
        final events = await _upcoming(group);
        if (isClosed || generation != _generation) return null;
        final busy = switch (state) {
          GroupDetailLoaded(:final busy) => busy,
          _ => null,
        };
        emit(
          GroupDetailState.loaded(
            group: group,
            events: events,
            isGuest: _auth.currentUserId == null,
            busy: busy,
          ),
        );
        return null;
    }
  }

  /// 불은 멤버만 읽을 수 있다. 불 읽기가 실패해도 모닥 본문은 보인다.
  Future<List<ModakEvent>> _upcoming(Group group) async {
    if (!group.isMember) return const [];
    return switch (await _events.upcoming(group.id)) {
      Ok(value: final list) => list,
      Err() => const [],
    };
  }

  static Failure? failureOf(Result<void> result) => switch (result) {
    Err(:final failure) => failure,
    Ok() => null,
  };
}
