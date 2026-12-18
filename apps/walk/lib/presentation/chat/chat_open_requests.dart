import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../domain/chat/attachment/attachment_loader.dart';

/// 다른 기능이 새 물어보기 대화를 미리 채워 여는 것(2026-12-18, 번역의 [이어서 묻기]).
///
/// [files] 는 입력칸 첨부로 담는다(선택기 캐시에 둔 사본 — 보내면 작업 폴더로 옮겨지고 지워진다).
/// [questions] 는 첫 화면의 추천 질문 자리에 대신 보인다. [offerLabel] · [offer] 가 있으면 그 자리 위에 칩
/// 하나 — 누르면 [offer] 가 준 파일을 한 번 더 담는다(번역의 "사진 붙이기", D10a). 첫 질문을 보내 대화가
/// 생기면 [onConversation] 에 그 id 를 알린다.
class ChatSeed {
  const ChatSeed({
    required this.files,
    this.questions = const [],
    this.offerLabel,
    this.offer,
    this.onConversation,
  });

  final List<PickedFile> files;
  final List<String> questions;
  final String? offerLabel;
  final Future<PickedFile?> Function()? offer;
  final void Function(String conversationId)? onConversation;
}

/// 셸 · 다른 화면이 물어보기 탭([ChatTab])에 "이 대화를 열어 줘" · "이렇게 채워 새 대화를 열어 줘" 하고
/// 전하는 통로(2026-12-16, 시드 2026-12-18).
///
/// 자동 기억 스낵바의 [보기]로 연 위키에서 [대화 보기]를 고르면 셸이 물어보기 탭으로 바꾸고 이리로
/// 대화 id 를 보낸다 — 대화 cubit 은 탭이 소유해 셸이 직접 열 수 없다. 셸 위에 얹힌 화면(번역 결과)이
/// 보낼 때는 [tabRequests] 로 셸이 그 화면들을 닫고 물어보기 탭으로 바꾼다.
@lazySingleton
class ChatOpenRequests {
  final _controller = StreamController<String>.broadcast();
  final _seeds = StreamController<ChatSeed>.broadcast();
  final _tab = StreamController<void>.broadcast();

  ChatSeed? _pending;

  Stream<String> get requests => _controller.stream;

  /// 새 시드. 탭이 아직 없으면 [takeSeed] 로 받는다.
  Stream<ChatSeed> get seeds => _seeds.stream;

  /// 셸이 위 화면들을 닫고 물어보기 탭으로 바꿔야 한다.
  Stream<void> get tabRequests => _tab.stream;

  /// [conversationId] 를 연다. [switchTab] 이면 셸에 탭 전환도 부탁한다(셸 위 화면에서 보낼 때).
  void open(String conversationId, {bool switchTab = false}) {
    if (_controller.isClosed) return;
    _controller.add(conversationId);
    if (switchTab) _tab.add(null);
  }

  /// [seed] 로 새 대화를 연다. 탭이 듣고 있지 않아도 남겨 둔다([takeSeed]).
  void seed(ChatSeed seed) {
    if (_seeds.isClosed) return;
    _pending = seed;
    _seeds.add(seed);
    _tab.add(null);
  }

  /// 아직 받지 않은 시드를 꺼낸다(탭이 처음 만들어질 때). 꺼내면 비운다.
  ChatSeed? takeSeed() {
    final s = _pending;
    _pending = null;
    return s;
  }

  @disposeMethod
  Future<void> dispose() async {
    await _controller.close();
    await _seeds.close();
    await _tab.close();
  }
}
