import 'dart:async';

import 'package:injectable/injectable.dart';

/// 셸이 "이 저장 대화를 물어보기 탭에 열어 줘" 하고 [ChatTab] 에 전하는 통로(2026-12-16).
///
/// 자동 기억 스낵바의 [보기]로 연 위키에서 [대화 보기]를 고르면 셸이 물어보기 탭으로 바꾸고 이리로
/// 대화 id 를 보낸다 — 대화 cubit 은 탭이 소유해 셸이 직접 열 수 없다.
@lazySingleton
class ChatOpenRequests {
  final _controller = StreamController<String>.broadcast();

  Stream<String> get requests => _controller.stream;

  void open(String conversationId) {
    if (_controller.isClosed) return;
    _controller.add(conversationId);
  }

  @disposeMethod
  Future<void> dispose() => _controller.close();
}
