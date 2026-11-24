import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// 알람 울림 화면이 떠 있는지(뜨려는 참도). `AlarmRingListener` 가 쓰고, 그 위를 덮으면 안 되는 쪽이 본다.
@lazySingleton
class RingScreen extends ValueNotifier<bool> {
  RingScreen() : super(false);
}
