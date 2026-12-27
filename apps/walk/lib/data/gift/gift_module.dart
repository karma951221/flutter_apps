import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:permission/permission.dart';

import '../../domain/gift/ledger/repository/event_type_store.dart';
import '../../domain/gift/person/contacts_permission.dart';
import 'database/gift_database.dart';
import 'person/contacts_permission_source.dart';

/// getIt.reset · 테스트 해제 때 DB 를 닫는다.
FutureOr<void> disposeGiftDatabase(GiftDatabase db) => db.close();

/// 도구 › 주고받기의 DB 와 권한.
@module
abstract class GiftModule {
  /// `gift.sqlite`. 기능별 DB — 백업 · 복원이 DB 단위다.
  @LazySingleton(dispose: disposeGiftDatabase)
  GiftDatabase giftDatabase(EventTypeStore types) =>
      GiftDatabase(driftDatabase(name: 'gift'), saveLegacyTypes: types.save);

  @Named(contactsPermission)
  @lazySingleton
  PermissionRequester get contacts =>
      PermissionRequester(const ContactsPermissionSource());
}
