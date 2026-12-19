import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/chat/entity/conversation.dart';
import '../../../domain/chat/repository/chat_history_repository.dart';
import '../../../domain/chat/usecase/conversation_resume.dart';

/// 첫 화면의 이어가기 카드. 만들 때 가장 최근 대화를 구독하고 [ConversationResume.pick] 으로
/// 권할 대화(없으면 null)를 낸다. 권하는 동안 [ConversationResume.window] 를 벗어나는 때에
/// 맞춰 다시 판단한다 — 화면을 켜 둔 채 한 시간이 지나도 카드가 남지 않게.
///
/// 목록을 읽지 못하면 카드를 띄우지 않는다(첫 화면의 덤이라 오류를 알리지 않는다).
class ChatResumeCubit extends Cubit<Conversation?> {
  ChatResumeCubit(this._history, this._clock) : super(null) {
    try {
      _subscription = _history.latest().listen(
        (latest) {
          _latest = latest;
          _evaluate();
        },
        onError: (Object _) {
          _latest = null;
          _evaluate();
        },
      );
    } on Object {
      _subscription = null;
    }
  }

  final ChatHistoryRepository _history;
  final Clock _clock;
  StreamSubscription<Conversation?>? _subscription;
  Timer? _expiry;
  Conversation? _latest;

  void _evaluate() {
    if (isClosed) return;
    _expiry?.cancel();
    _expiry = null;
    final now = _clock.now();
    final pick = ConversationResume.pick(_latest, now);
    emit(pick);
    if (pick != null) {
      _expiry = Timer(ConversationResume.remaining(pick, now), _evaluate);
    }
  }

  @override
  Future<void> close() async {
    _expiry?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
