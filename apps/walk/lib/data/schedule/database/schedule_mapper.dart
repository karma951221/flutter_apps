import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../domain/schedule/entity/event_category.dart';
import '../../../domain/schedule/entity/event_exception.dart';
import '../../../domain/schedule/entity/recurrence.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import 'schedule_database.dart';

/// 알림 목록을 글로. 오름차순 · 중복 없음 · 최대 5개로 맞춘다.
String encodeReminders(List<int> minutes) =>
    jsonEncode(normalizeReminders(minutes));

/// 깨진 글은 빈 목록.
List<int> decodeReminders(String? text) {
  if (text == null) return const [];
  try {
    final v = jsonDecode(text);
    if (v is! List) return const [];
    return normalizeReminders([
      for (final e in v)
        if (e is int) e,
    ]);
  } on FormatException {
    return const [];
  }
}

List<int> normalizeReminders(List<int> minutes) =>
    (minutes.toSet().toList()..sort()).take(5).toList(growable: false);

String _wall(DateTime t, bool allDay) =>
    allDay ? formatWallDate(t) : formatWallClock(t);

EventCategory categoryFromRow(CategoryRow r) => EventCategory(
  id: r.id,
  name: r.name,
  color: r.color,
  visible: r.visible,
  sort: r.sort,
  isDefault: r.isDefault,
);

CategoriesCompanion categoryToCompanion(EventCategory c) => CategoriesCompanion(
  id: Value(c.id),
  name: Value(c.name),
  color: Value(c.color),
  visible: Value(c.visible),
  sort: Value(c.sort),
  isDefault: Value(c.isDefault),
);

ScheduleEvent eventFromRow(EventRow r) {
  final text = r.rule;
  final rule = text == null ? null : Recurrence.tryParse(text);
  return ScheduleEvent(
    id: r.id,
    content: EventContent(
      categoryId: r.categoryId,
      title: r.title,
      note: r.note,
      place: r.place,
      lat: r.lat,
      lng: r.lng,
      allDay: r.allDay,
      start: parseWallClock(r.startAt),
      end: parseWallClock(r.endAt),
      reminders: decodeReminders(r.reminders),
    ),
    rule: rule,
    rawRule: rule == null ? text : null,
    createdAt: parseWallClock(r.createdAt),
    updatedAt: parseWallClock(r.updatedAt),
    deletedAt: r.deletedAt == null ? null : parseWallClock(r.deletedAt!),
  );
}

EventsCompanion eventToCompanion(ScheduleEvent e) {
  final c = e.content;
  return EventsCompanion(
    id: Value(e.id),
    categoryId: Value(c.categoryId),
    title: Value(c.title),
    note: Value(c.note),
    place: Value(c.place),
    lat: Value(c.lat),
    lng: Value(c.lng),
    allDay: Value(c.allDay),
    startAt: Value(_wall(c.start, c.allDay)),
    endAt: Value(_wall(c.end, c.allDay)),
    // 읽을 수 없는 규칙은 원문 그대로 되쓴다.
    rule: Value(e.rule?.toRRule() ?? e.rawRule),
    reminders: Value(encodeReminders(c.reminders)),
    createdAt: Value(formatWallClock(e.createdAt)),
    updatedAt: Value(formatWallClock(e.updatedAt)),
    deletedAt: Value(
      e.deletedAt == null ? null : formatWallClock(e.deletedAt!),
    ),
  );
}

EventException exceptionFromRow(ExceptionRow r) {
  final content = r.cancelled || r.startAt == null
      ? null
      : EventContent(
          categoryId: r.categoryId ?? kDefaultCategoryId,
          title: r.title ?? '',
          note: r.note ?? '',
          place: r.place ?? '',
          lat: r.lat,
          lng: r.lng,
          allDay: r.allDay ?? false,
          start: parseWallClock(r.startAt!),
          end: parseWallClock(r.endAt ?? r.startAt!),
          reminders: decodeReminders(r.reminders),
        );
  return EventException(
    eventId: r.eventId,
    occurrenceDay: parseWallClock(r.occurrenceDay),
    cancelled: r.cancelled,
    overrideContent: content,
    updatedAt: parseWallClock(r.updatedAt),
  );
}

ExceptionsCompanion exceptionToCompanion(EventException x) {
  final c = x.cancelled ? null : x.overrideContent;
  return ExceptionsCompanion(
    eventId: Value(x.eventId),
    occurrenceDay: Value(formatWallDate(x.occurrenceDay)),
    cancelled: Value(x.cancelled),
    categoryId: Value(c?.categoryId),
    title: Value(c?.title),
    note: Value(c?.note),
    place: Value(c?.place),
    lat: Value(c?.lat),
    lng: Value(c?.lng),
    allDay: Value(c?.allDay),
    startAt: Value(c == null ? null : _wall(c.start, c.allDay)),
    endAt: Value(c == null ? null : _wall(c.end, c.allDay)),
    reminders: Value(c == null ? null : encodeReminders(c.reminders)),
    updatedAt: Value(formatWallClock(x.updatedAt)),
  );
}
