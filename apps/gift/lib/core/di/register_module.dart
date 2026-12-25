import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:permission/permission.dart';

import '../../data/database/gift_database.dart';
import '../../data/person/contacts_permission_source.dart';

const contactsPermission = 'contactsPermission';

/// getIt.reset · 테스트 해제 때 DB 를 닫는다.
FutureOr<void> disposeGiftDatabase(GiftDatabase db) => db.close();

@module
abstract class RegisterModule {
  /// 파일은 `app_flutter/gift.sqlite`. 이름을 바꾸면 자동 백업 규칙(res/xml)도 바꾼다.
  @LazySingleton(dispose: disposeGiftDatabase)
  GiftDatabase get database => GiftDatabase(driftDatabase(name: 'gift'));

  @Named(contactsPermission)
  @lazySingleton
  PermissionRequester get contacts =>
      PermissionRequester(const ContactsPermissionSource());
}
