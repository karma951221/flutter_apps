import 'package:l10n/l10n.dart';

import '../format/schedule_format.dart';

/// 마감 날짜 글 — 오늘 · 내일 · `12월 9일 (화)` 처럼 일정과 같은 날짜 글.
String todoDueLabel(AppLocalizations l10n, DateTime due, DateTime now) =>
    ScheduleFormat.dayLabel(l10n, due, now);
