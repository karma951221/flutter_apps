import 'dart:async';

import 'package:injectable/injectable.dart';

import 'ai_action.dart';

/// AI 가 바꾼(또는 되돌린) 기능을 앱 전체에 알린다 — 물어보기 탭과 AI 모드가 같이 낸다. 저장소 변화를 듣지
/// 않는 화면(알람 목록 · 앱 위 테마 · 걸음 목표)을 셸이 다시 읽게 한다.
@lazySingleton
class AiActionChanges {
  final _changes = StreamController<AiActionArea>.broadcast();

  Stream<AiActionArea> get changes => _changes.stream;

  void notify(AiActionArea area) => _changes.add(area);
}
