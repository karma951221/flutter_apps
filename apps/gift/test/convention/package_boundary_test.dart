import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('백엔드가 없고 다른 앱의 feature 패키지에 기대지 않는다', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(RegExp(r'^\s+feature_', multiLine: true).hasMatch(pubspec), isFalse);
    expect(pubspec, isNot(contains('supabase_flutter:')));
  });

  test('자동 백업의 세 목록이 같다', () {
    const dir = 'android/app/src/main/res/xml';
    Set<String> includes(String text) => {
      for (final m in RegExp('<include [^>]+>').allMatches(text)) m.group(0)!,
    };
    final old = includes(File('$dir/backup_rules.xml').readAsStringSync());
    final now = File('$dir/data_extraction_rules.xml').readAsStringSync();
    final [cloud, device] = now.split('<device-transfer>');

    expect(old, contains(contains('app_flutter/gift.sqlite"')));
    expect(includes(cloud), old);
    expect(includes(device), old);
  });
}
