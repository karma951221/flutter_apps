import 'dart:async';

import 'package:injectable/injectable.dart';

/// AI 모드가 열 수 있는 화면 — 탭 · 상단 탭 · 기능 설정. 셸이 [AiScreenRequests] 를 듣고 연다.
enum AiScreen {
  alarm,
  schedule,
  weather,
  diary,
  map,
  walk,
  feed,
  chat,
  settings,
  alarmSettings,
  scheduleSettings,
  diarySettings,
  walkSettings,
  mapSettings,
  chatSettings,
  backup,
}

/// `screen_open` 이 낸 화면 열기 요청. 셸이 듣는다(도메인은 화면을 모른다).
@lazySingleton
class AiScreenRequests {
  final _requests = StreamController<AiScreen>.broadcast();

  Stream<AiScreen> get requests => _requests.stream;

  /// 듣는 셸이 없으면(테스트 · 백그라운드) false — 모델에 열지 못했다고 알린다.
  bool open(AiScreen screen) {
    if (!_requests.hasListener) return false;
    _requests.add(screen);
    return true;
  }
}
