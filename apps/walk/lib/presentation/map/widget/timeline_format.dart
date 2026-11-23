import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';

import '../../../domain/location/entity/timeline_item.dart';
import '../../../domain/location/geo/geo_math.dart';

/// 머문 시간 표기 — `45분` · `8시간` · `1시간 20분`.
String formatStayDuration(AppLocalizations l10n, Duration d) {
  final minutes = d.inMinutes.remainder(60);
  if (d.inHours == 0) return l10n.walkMapDurationMinutes(d.inMinutes);
  if (minutes == 0) return l10n.walkMapDurationHours(d.inHours);
  return l10n.walkMapDurationHoursMinutes(d.inHours, minutes);
}

/// 거리 표기 — `320 m` · `3.2 km`.
String formatRouteDistance(AppLocalizations l10n, double meters) =>
    meters < 1000
    ? l10n.walkDistanceMeters(meters.round())
    : l10n.walkDistanceKm((meters / 1000).toStringAsFixed(1));

/// `09:10`. [showDate] 면 날짜를 붙인다.
String formatClock(
  AppLocalizations l10n,
  DateTime at, {
  bool showDate = false,
}) =>
    (showDate
            ? DateFormat.MMMd(l10n.localeName).add_Hm()
            : DateFormat.Hm(l10n.localeName))
        .format(at.toLocal());

/// `09:10 ~ 18:00`. [showDate] 면 시작 앞에(끝이 다른 날이면 끝에도) 날짜를 붙인다.
/// [ongoing] 이면 끝은 "지금".
String formatTimeRange(
  AppLocalizations l10n,
  DateTime start,
  DateTime end, {
  bool showDate = false,
  bool ongoing = false,
}) {
  final s = start.toLocal();
  final e = end.toLocal();
  final sameDay = s.year == e.year && s.month == e.month && s.day == e.day;
  return l10n.walkMapTimeRange(
    formatClock(l10n, s, showDate: showDate),
    ongoing
        ? l10n.walkMapNow
        : formatClock(l10n, e, showDate: showDate && !sameDay),
  );
}

/// 머문 곳 이름. [names] 는 `gridKey` → 이름. 없으면 null.
String? visitName(Map<String, String> names, TimelineVisit visit) =>
    names[gridKey(visit.stay.lat, visit.stay.lng)];

/// 이동 행 제목 — `집 → 회사`. 모르는 끝은 지어내지 않는다.
String moveTitle(
  AppLocalizations l10n,
  TimelineMove move,
  Map<String, String> names, {
  bool ongoing = false,
}) {
  String? label(TimelineVisit? v) => v == null
      ? null
      : visitName(names, v) ?? l10n.walkMapStopNumber(v.number);
  final from = label(move.from);
  final to = label(move.to) ?? (ongoing ? l10n.walkMapCurrentPlace : null);
  return switch ((from, to)) {
    (final from?, final to?) => l10n.walkMapMoveBetween(from, to),
    (final from?, null) => l10n.walkMapMoveFrom(from),
    (null, final to?) when ongoing && move.to == null =>
      l10n.walkMapMoveBetween(l10n.walkMapMoveUnknown, to),
    (null, final to?) => l10n.walkMapMoveTo(to),
    (null, null) => l10n.walkMapMoveUnknown,
  };
}
