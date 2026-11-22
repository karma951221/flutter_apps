import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('모닥은 Supabase 를 직접 쓰고 트레이더 feature 패키지는 의존하지 않는다', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final dependencies = pubspec
        .split('dependencies:')[1]
        .split('dev_dependencies:')[0];

    expect(
      RegExp(r'^\s+feature_', multiLine: true).hasMatch(dependencies),
      isFalse,
    );
    // 공유 패키지는 core · design_system · l10n 만(기획서 §4).
    expect(dependencies, contains('supabase_flutter:'));
  });

  test('Supabase SDK 타입은 data · core 밖으로 나가지 않는다(아키텍처 규칙 ①)', () {
    final offenders = [
      for (final dir in ['lib/domain', 'lib/presentation'])
        for (final file in Directory(dir).listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              file.readAsStringSync().contains('package:supabase_flutter'))
            file.path,
    ];

    expect(offenders, isEmpty);
  });

  test('domain 은 Flutter 에 의존하지 않는다(아키텍처 규칙 ⑤)', () {
    final offenders = [
      for (final file in Directory('lib/domain').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            file.readAsStringSync().contains('package:flutter/'))
          file.path,
    ];

    expect(offenders, isEmpty);
  });
}
