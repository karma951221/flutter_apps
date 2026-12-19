import '../entity/diary_entry.dart';
import '../entity/tag_name.dart';
import 'diary_view_mode.dart';

/// 폴더 한 칸 — 이름(달이면 그 달 1일의 키), 기록 수, 마지막 기록 시각.
final class DiaryFolder {
  const DiaryFolder({
    required this.key,
    required this.count,
    required this.last,
    this.month,
  });

  /// 스토리 id · 장소 이름 · 태그 이름 · 달 키(`2026-12`).
  final String key;
  final int count;
  final DateTime last;

  /// 달 폴더면 그 달 1일 0시.
  final DateTime? month;
}

/// 달력 · 폴더 보기의 묶기. 순수 함수 — 피드가 이미 들고 있는 기록 목록에서 센다(휴지통 제외는 저장소가 했다).
abstract final class DiaryFolders {
  static DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  /// 날짜(0시) → 그날 기록(최신순).
  static Map<DateTime, List<DiaryEntry>> byDay(List<DiaryEntry> entries) {
    final out = <DateTime, List<DiaryEntry>>{};
    for (final e in entries) {
      (out[dayOf(e.occurredAt)] ??= []).add(e);
    }
    for (final list in out.values) {
      list.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    }
    return out;
  }

  /// [month] 달의 기록(최신순).
  static List<DiaryEntry> inMonth(List<DiaryEntry> entries, DateTime month) => [
    for (final e in entries)
      if (e.occurredAt.year == month.year && e.occurredAt.month == month.month)
        e,
  ]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

  /// 기준별 폴더. 달은 최신 달부터, 나머지는 기록 수 → 마지막 기록 최신순.
  static List<DiaryFolder> group(
    List<DiaryEntry> entries,
    DiaryFolderGroup by,
  ) {
    final count = <String, int>{};
    final last = <String, DateTime>{};
    final months = <String, DateTime>{};
    void add(String key, DiaryEntry e) {
      count[key] = (count[key] ?? 0) + 1;
      final prev = last[key];
      if (prev == null || e.occurredAt.isAfter(prev)) last[key] = e.occurredAt;
    }

    for (final e in entries) {
      switch (by) {
        case DiaryFolderGroup.month:
          final m = DateTime(e.occurredAt.year, e.occurredAt.month);
          final key = monthKey(m);
          months[key] = m;
          add(key, e);
        case DiaryFolderGroup.story:
          add(e.storyId, e);
        case DiaryFolderGroup.place:
          final name = e.location?.placeName?.trim();
          if (name != null && name.isNotEmpty) add(name, e);
        case DiaryFolderGroup.tag:
          // 같은 기록 안에서 같은 태그(대소문자만 다른 것)는 한 번만.
          final seen = <String>{};
          for (final t in e.tags) {
            final name = t.trim();
            if (name.isEmpty || !seen.add(TagName.searchKey(name))) continue;
            add(name, e);
          }
      }
    }
    final folders = [
      for (final key in count.keys)
        DiaryFolder(
          key: key,
          count: count[key]!,
          last: last[key]!,
          month: months[key],
        ),
    ];
    if (by == DiaryFolderGroup.month) {
      folders.sort((a, b) => b.month!.compareTo(a.month!));
    } else {
      folders.sort(
        (a, b) =>
            a.count != b.count ? b.count - a.count : b.last.compareTo(a.last),
      );
    }
    return folders;
  }

  static String monthKey(DateTime m) =>
      '${m.year.toString().padLeft(4, '0')}-${m.month.toString().padLeft(2, '0')}';
}
