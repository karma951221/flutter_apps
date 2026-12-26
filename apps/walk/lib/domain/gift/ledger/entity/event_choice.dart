import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/calendar_date.dart';

part 'event_choice.freezed.dart';

/// 기록을 어느 행사에 붙일지.
@freezed
sealed class EventChoice with _$EventChoice {
  /// 기준 날짜로 찾고, 없으면 저장할 때 만든다.
  const factory EventChoice.auto(CalendarDate date) = AutoEvent;

  const factory EventChoice.existing(String eventId) = ExistingEvent;

  /// 비슷한 행사가 있어도 붙이지 않고 새로 만든다.
  const factory EventChoice.create({
    required CalendarDate date,
    required String title,
  }) = NewEvent;
}
