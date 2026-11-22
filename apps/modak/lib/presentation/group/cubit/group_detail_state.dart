import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/event/entity/modak_event.dart';
import '../../../domain/group/entity/group.dart';

part 'group_detail_state.freezed.dart';

/// 모닥 상세에서 서버에 보내는 동작.
enum GroupDetailAction { join, leave, close }

/// 모닥 상세.
@freezed
sealed class GroupDetailState with _$GroupDetailState {
  const factory GroupDetailState.loading() = GroupDetailLoading;

  /// [events] 는 다가오는 불(멤버만 읽는다 — 비멤버 · 손님은 늘 빈 목록).
  /// [isGuest] 는 로그인하지 않았다. [busy] 는 지금 보내는 중인 동작.
  const factory GroupDetailState.loaded({
    required Group group,
    @Default([]) List<ModakEvent> events,
    @Default(false) bool isGuest,
    GroupDetailAction? busy,
  }) = GroupDetailLoaded;

  const factory GroupDetailState.failed(Failure failure) = GroupDetailFailed;
}
