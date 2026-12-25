import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:walk/domain/backup/backup_area_id.dart';
import 'package:walk/domain/backup/restore_notice.dart';
import 'package:walk/presentation/backup/widget/backup_area_labels.dart';

void main() {
  String? counts(String locale, BackupAreaId id, Map<String, int> c) =>
      lookupAppLocalizations(Locale(locale)).backupAreaCounts(id, c);

  test('wiki and alarm counts carry a unit in every language', () {
    expect(counts('ko', BackupAreaId.wiki, {'notes': 25}), '메모 25개');
    expect(counts('ko', BackupAreaId.alarm, {'alarms': 4}), '알람 4개');
    expect(counts('en', BackupAreaId.wiki, {'notes': 25}), '25 notes');
    expect(counts('en', BackupAreaId.wiki, {'notes': 1}), '1 note');
    expect(counts('en', BackupAreaId.wiki, {'notes': 0}), '0 notes');
    expect(counts('en', BackupAreaId.alarm, {'alarms': 4}), '4 alarms');
    expect(counts('en', BackupAreaId.alarm, {'alarms': 1}), '1 alarm');
    expect(counts('ja', BackupAreaId.wiki, {'notes': 25}), 'メモ 25件');
    expect(counts('ja', BackupAreaId.alarm, {'alarms': 4}), 'アラーム 4件');
  });

  test('주고받기는 사람과 기록 수를 함께 보인다', () {
    for (final (locale, name) in [
      ('ko', '주고받기'),
      ('en', 'Give & Take'),
      ('ja', 'やりとり'),
    ]) {
      final l10n = lookupAppLocalizations(Locale(locale));
      expect(l10n.backupAreaName(BackupAreaId.gift), name);
    }
    const n = {'people': 1, 'records': 2};
    expect(counts('ko', BackupAreaId.gift, n), '사람 1명 · 기록 2개');
    expect(counts('en', BackupAreaId.gift, n), '1 person · 2 records');
    expect(counts('ja', BackupAreaId.gift, n), '1人 · 記録2件');
  });

  test(
    'schedule has a name, a count and a resync notice in every language',
    () {
      expect(counts('ko', BackupAreaId.schedule, {'events': 3}), '일정 3개');
      expect(counts('en', BackupAreaId.schedule, {'events': 1}), '1 event');
      expect(counts('en', BackupAreaId.schedule, {'events': 3}), '3 events');
      expect(counts('ja', BackupAreaId.schedule, {'events': 3}), '予定 3件');
      for (final locale in ['ko', 'en', 'ja']) {
        final l10n = lookupAppLocalizations(Locale(locale));
        for (final id in BackupAreaId.values) {
          expect(l10n.backupAreaName(id), isNotEmpty, reason: '$locale $id');
        }
        expect(
          l10n.restoreNotice(RestoreNotice.scheduleReminderResyncFailed),
          isNotEmpty,
        );
      }
    },
  );
}
