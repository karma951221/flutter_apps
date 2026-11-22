import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/event/entity/modak_event.dart';
import '../../../domain/group/entity/group.dart';

part 'home_state.freezed.dart';

/// 다가오는 불 한 줄 — 어느 모닥의 불인지 함께 보인다.
@freezed
class HomeEvent with _$HomeEvent {
  @override
  final ModakEvent event;
  @override
  final String groupName;

  const HomeEvent({required this.event, required this.groupName});
}

/// 내 모닥 탭.
@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState.loading() = HomeLoading;

  /// [events] 는 꺼지지 않은 다가오는 불, 이른 것부터 최대 [HomeState.eventsMax] 개.
  const factory HomeState.loaded({
    required List<Group> groups,
    required List<HomeEvent> events,
  }) = HomeLoaded;

  const factory HomeState.failed(Failure failure) = HomeFailed;

  /// 다가오는 불 묶음에 보일 최대 개수.
  static const eventsMax = 5;
}
