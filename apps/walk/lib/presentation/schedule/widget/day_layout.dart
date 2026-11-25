import 'dart:math';

import '../../../domain/schedule/entity/occurrence.dart';
import '../../../domain/schedule/entity/schedule_event.dart';
import '../../../domain/schedule/entity/wall_clock.dart';
import '../../../domain/schedule/usecase/occurrences.dart';

/// 시간 눈금에 그리는 최소 길이(분). 이보다 짧은 일정도 이만큼 차지하고 이 길이로 겹친다.
const kMinVisibleMinutes = 15;

/// 눈금이 아니라 위의 종일 칸에 보이는지 — 종일이거나 24시간 이상.
bool showsInAllDayStrip(EventContent c) =>
    c.allDay || wallDifference(c.end, c.start) >= const Duration(days: 1);

/// 하루 눈금 안의 일정 한 조각. 자리는 벽시계로 자정부터의 분이라 DST 날에도 하루가 1,440분이다.
class DaySlot {
  const DaySlot({
    required this.occurrence,
    required this.start,
    required this.end,
    required this.column,
    required this.columns,
  });

  final Occurrence occurrence;

  /// 보이는 시작 · 끝(분). 길이는 [kMinVisibleMinutes] 이상.
  final int start;
  final int end;

  /// 겹친 묶음 안에서의 열과 그 묶음의 열 수.
  final int column;
  final int columns;
}

/// [day] 의 눈금에 놓을 조각 — 자정을 넘는 일정은 그날 부분만. 시작이 이른 것부터, 같으면 긴 것부터.
///
/// 이어서 겹치는 일정은 한 묶음이고 묶음의 열 수를 함께 쓴다. 맞닿기만 한 것은 겹치지 않는다.
List<DaySlot> layoutDay(Iterable<Occurrence> all, DateTime day) {
  final pieces = [for (final o in all) ?_piece(o, day)]
    ..sort((a, b) {
      final s = a.start.compareTo(b.start);
      if (s != 0) return s;
      final e = b.end.compareTo(a.end);
      return e != 0 ? e : _compareIds(a.occurrence, b.occurrence);
    });

  final result = <DaySlot>[];
  var cluster = <(_Piece, int)>[];
  var columnEnds = <int>[];
  void close() {
    for (final (p, column) in cluster) {
      result.add(
        DaySlot(
          occurrence: p.occurrence,
          start: p.start,
          end: p.end,
          column: column,
          columns: columnEnds.length,
        ),
      );
    }
    cluster = [];
    columnEnds = [];
  }

  for (final p in pieces) {
    if (columnEnds.isNotEmpty && p.start >= columnEnds.reduce(max)) close();
    var column = columnEnds.indexWhere((end) => end <= p.start);
    if (column < 0) {
      column = columnEnds.length;
      columnEnds.add(p.end);
    } else {
      columnEnds[column] = p.end;
    }
    cluster.add((p, column));
  }
  close();
  return result;
}

typedef _Piece = ({Occurrence occurrence, int start, int end});

/// [o] 가 [day] 에 걸친 부분. 걸치지 않거나 종일 칸의 것이면 null.
_Piece? _piece(Occurrence o, DateTime day) {
  final c = o.content;
  if (showsInAllDayStrip(c)) return null;
  final midnight = dayNumber(day) * Duration.minutesPerDay;
  final start = _wallMinutes(c.start) - midnight;
  final end = max(start, _wallMinutes(c.end) - midnight);
  if (start >= Duration.minutesPerDay) return null;
  // 자정 정각에 끝난 것은 앞날의 것 — 자정 정각의 길이 0 은 그날의 것이다.
  if (end <= 0 && start < 0) return null;
  final visibleStart = min(
    max(start, 0),
    Duration.minutesPerDay - kMinVisibleMinutes,
  );
  return (
    occurrence: o,
    start: visibleStart,
    end: max(
      min(end, Duration.minutesPerDay),
      visibleStart + kMinVisibleMinutes,
    ),
  );
}

int _wallMinutes(DateTime t) =>
    dayNumber(t) * Duration.minutesPerDay +
    t.hour * Duration.minutesPerHour +
    t.minute;

/// 종일 칸의 막대 하나.
class AllDayBar {
  const AllDayBar({
    required this.occurrence,
    required this.column,
    required this.span,
    required this.row,
  });

  final Occurrence occurrence;

  /// 첫 칸과 칸 수.
  final int column;
  final int span;
  final int row;
}

/// 이어진 날들 [days] 의 종일 칸 막대 — 며칠짜리는 한 막대로, 겹치면 다음 줄로.
List<AllDayBar> layoutAllDay(Iterable<Occurrence> all, List<DateTime> days) {
  final first = dayNumber(days.first);
  final spans = <({Occurrence occurrence, int from, int to})>[];
  for (final o in all) {
    if (!showsInAllDayStrip(o.content)) continue;
    final (start, end) = coveredRange(o.content);
    final from = max(dayNumber(start) - first, 0);
    final to = min(dayNumber(end) - first, days.length - 1);
    if (from <= to) spans.add((occurrence: o, from: from, to: to));
  }
  spans.sort((a, b) {
    final s = a.from.compareTo(b.from);
    if (s != 0) return s;
    final e = b.to.compareTo(a.to);
    return e != 0 ? e : _compareIds(a.occurrence, b.occurrence);
  });

  final rowEnds = <int>[];
  final result = <AllDayBar>[];
  for (final s in spans) {
    var row = rowEnds.indexWhere((end) => end < s.from);
    if (row < 0) {
      row = rowEnds.length;
      rowEnds.add(s.to);
    } else {
      rowEnds[row] = s.to;
    }
    result.add(
      AllDayBar(
        occurrence: s.occurrence,
        column: s.from,
        span: s.to - s.from + 1,
        row: row,
      ),
    );
  }
  return result;
}

int _compareIds(Occurrence a, Occurrence b) {
  final id = a.eventId.compareTo(b.eventId);
  return id != 0 ? id : a.occurrenceDay.compareTo(b.occurrenceDay);
}
