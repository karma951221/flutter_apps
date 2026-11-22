import 'package:core/core.dart';

import '../entity/event_draft.dart';

/// 불 지피기 입력 규칙(events 결정 1) — 제목 2~40 · 설명 ≤500 · 곳 1~60 · 정원 2~100(선택) ·
/// 시각은 지금으로부터 [minLeadTime] 뒤 이후. 서버는 "미래"만 보지만 앱은 여유를 둔다 —
/// 폼을 채우는 사이 시각이 지나 서버가 `starts_in_past` 로 거부하는 일을 줄인다.
///
/// 길이는 Postgres `char_length` 와 같은 코드 포인트 수로 센다. [Clock] 은 테스트가 고정한다.
class EventInputPolicy {
  const EventInputPolicy(this._clock);

  final Clock _clock;

  static const titleMin = 2;
  static const titleMax = 40;
  static const descriptionMax = 500;
  static const placeMax = 60;
  static const capacityMin = 2;
  static const capacityMax = 100;
  static const minLeadTime = Duration(minutes: 10);

  Result<EventDraft> normalize(EventDraft draft) {
    final title = draft.title.trim();
    final description = draft.description?.trim();
    final place = draft.place.trim();
    final capacity = draft.capacity;

    final titleLength = title.runes.length;
    if (titleLength < titleMin || titleLength > titleMax) {
      return _err(
        '제목은 $titleMin자 이상 $titleMax자 이하여야 합니다',
        'title',
        FailureCode.eventTitleLength,
      );
    }
    if (description != null && description.runes.length > descriptionMax) {
      return _err(
        '설명은 $descriptionMax자 이하여야 합니다',
        'description',
        FailureCode.eventDescriptionTooLong,
      );
    }
    if (place.isEmpty || place.runes.length > placeMax) {
      return _err(
        '곳은 1자 이상 $placeMax자 이하여야 합니다',
        'place',
        FailureCode.eventPlaceLength,
      );
    }
    if (capacity != null &&
        (capacity < capacityMin || capacity > capacityMax)) {
      return _err(
        '정원은 $capacityMin명에서 $capacityMax명 사이여야 합니다',
        'capacity',
        FailureCode.eventCapacityInvalid,
      );
    }
    if (draft.startsAt.isBefore(_clock.now().add(minLeadTime))) {
      return _err(
        '시작 시각은 지금부터 10분 뒤 이후여야 합니다',
        'startsAt',
        FailureCode.eventStartsTooSoon,
      );
    }
    return Ok(
      EventDraft(
        title: title,
        description: description == null || description.isEmpty
            ? null
            : description,
        startsAt: draft.startsAt,
        place: place,
        capacity: capacity,
      ),
    );
  }

  static Result<EventDraft> _err(
    String message,
    String field,
    FailureCode code,
  ) => Err(
    Failure.validation(message: message, field: field, failureCode: code),
  );
}
