import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_form_state.freezed.dart';

enum EventFormStatus {
  /// 고치는 중.
  editing,

  /// 만드는 중.
  saving,

  /// 만들었다 — 화면이 [EventFormState.createdId] 로 떠난다.
  saved,
}

/// 불 지피기 폼. 제목 · 설명 · 곳 · 정원 글자는 화면의 입력칸이 들고, 만들 때 넘긴다.
@freezed
class EventFormState with _$EventFormState {
  @override
  final EventFormStatus status;

  /// 고른 날짜(시각은 버린다).
  @override
  final DateTime? day;

  /// 고른 시각(자정부터).
  @override
  final Duration? timeOfDay;

  /// 확인 · 만들기 실패. `field`(title · description · place · capacity · startsAt)는 입력칸 아래에.
  @override
  final Failure? failure;

  @override
  final String? createdId;

  const EventFormState({
    this.status = EventFormStatus.editing,
    this.day,
    this.timeOfDay,
    this.failure,
    this.createdId,
  });

  /// 고른 날짜 + 시각(로컬). 둘 중 하나라도 없으면 null.
  DateTime? get startsAt {
    final d = day;
    final t = timeOfDay;
    if (d == null || t == null) return null;
    return DateTime(
      d.year,
      d.month,
      d.day,
      t.inHours,
      t.inMinutes.remainder(60),
    );
  }

  /// 날짜와 시각을 골라야 누를 수 있다. 나머지는 `EventInputPolicy` 가 칸마다 알려 준다.
  bool get canSubmit => status == EventFormStatus.editing && startsAt != null;
}
