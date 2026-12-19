import 'package:flutter_test/flutter_test.dart';
import 'package:walk/domain/chat/entity/conversation.dart';
import 'package:walk/domain/chat/usecase/conversation_resume.dart';

final _now = DateTime(2026, 12, 16, 9);

Conversation _updated(DateTime at) => Conversation(
  id: 'c1',
  title: '산책 기록',
  titleEdited: false,
  createdAt: at,
  updatedAt: at,
  turnCount: 1,
);

void main() {
  group('pick', () {
    test('대화가 없으면 null', () {
      expect(ConversationResume.pick(null, _now), isNull);
    });

    test('방금 고친 대화는 권한다', () {
      final c = _updated(_now);
      expect(ConversationResume.pick(c, _now), c);
    });

    test('1시간에서 1초 모자라면 권하고, 딱 1시간이면 권하지 않는다', () {
      final inside = _updated(
        _now.subtract(ConversationResume.window - const Duration(seconds: 1)),
      );
      final edge = _updated(_now.subtract(ConversationResume.window));
      final past = _updated(_now.subtract(const Duration(hours: 3)));

      expect(ConversationResume.pick(inside, _now), inside);
      expect(ConversationResume.pick(edge, _now), isNull);
      expect(ConversationResume.pick(past, _now), isNull);
    });

    test('앞으로의 시각(시계가 뒤로 감)은 권하지 않는다', () {
      final future = _updated(_now.add(const Duration(minutes: 1)));
      expect(ConversationResume.pick(future, _now), isNull);
    });
  });

  test('remaining 은 1시간을 벗어나기까지 남은 시간(지났으면 0)', () {
    final c = _updated(_now.subtract(const Duration(minutes: 45)));
    expect(ConversationResume.remaining(c, _now), const Duration(minutes: 15));
    expect(
      ConversationResume.remaining(c, _now.add(const Duration(hours: 1))),
      Duration.zero,
    );
  });
}
