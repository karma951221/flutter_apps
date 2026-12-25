import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission/permission.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk/core/di/injection.dart';
import 'package:walk/data/backup/area/gift_backup_area.dart';
import 'package:walk/domain/backup/backup_area_id.dart';
import 'package:walk/domain/backup/backup_area_source.dart';
import 'package:walk/domain/gift/ledger/repository/last_event_type_store.dart';
import 'package:walk/domain/gift/ledger/usecase/ledger_use_case.dart';
import 'package:walk/domain/gift/note/usecase/note_use_case.dart';
import 'package:walk/domain/gift/person/contacts_permission.dart';
import 'package:walk/domain/gift/person/usecase/person_use_case.dart';
import 'package:walk/domain/gift/record/usecase/record_use_case.dart';

/// 화면이 `getIt` 으로 꺼내는 것들이 실제 DI 그래프에서 풀리는지.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('선물 유스케이스 · 권한 · 백업 영역이 풀린다', () async {
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = TestWidgetsFlutterBinding.instance.defaultBinaryMessenger;
    final tmp = Directory.systemTemp.createTempSync('gift_di_test');
    addTearDown(() => tmp.deleteSync(recursive: true));
    messenger.setMockMethodCallHandler(paths, (_) async => tmp.path);
    addTearDown(() => messenger.setMockMethodCallHandler(paths, null));
    SharedPreferences.setMockInitialValues({});
    await getIt.reset();
    addTearDown(getIt.reset);
    await configureDependencies();

    expect(getIt<PersonUseCase>(), isNotNull);
    expect(getIt<RecordUseCase>(), isNotNull);
    expect(getIt<NoteUseCase>(), isNotNull);
    expect(getIt<LedgerUseCase>(), isNotNull);
    expect(getIt<LastEventTypeStore>(), isNotNull);
    expect(
      getIt<PermissionRequester>(instanceName: contactsPermission),
      isNotNull,
    );
    expect(getIt<GiftBackupArea>(), isNotNull);
    // 백업 화면의 영역 순서와 같다.
    expect(
      getIt<List<BackupAreaSource>>().map((a) => a.id),
      BackupAreaId.values,
    );
  });
}
