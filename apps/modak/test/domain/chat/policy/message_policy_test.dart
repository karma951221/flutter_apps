import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modak/domain/chat/policy/message_policy.dart';

import '../../../support/fakes.dart';

void main() {
  test('앞뒤 공백을 지운다', () {
    expect(valueOf(MessagePolicy.normalize('  안녕  ')), '안녕');
  });

  test('공백만이면 messageContentRequired', () {
    expect(
      codeOf(MessagePolicy.normalize(' \n ')),
      FailureCode.messageContentRequired,
    );
  });

  test('1000자는 되고 1001자는 messageTooLong', () {
    expect(codeOf(MessagePolicy.normalize('a' * 1000)), isNull);
    expect(
      codeOf(MessagePolicy.normalize('a' * 1001)),
      FailureCode.messageTooLong,
    );
  });
}
