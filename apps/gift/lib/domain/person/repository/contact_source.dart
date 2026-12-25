import 'package:core/core.dart';

import '../entity/device_contact.dart';

/// 기기 전화번호부. 읽기만 한다. 권한은 부르는 쪽이 먼저 확인한다.
abstract interface class ContactSource {
  Future<Result<List<DeviceContact>>> load();
}
