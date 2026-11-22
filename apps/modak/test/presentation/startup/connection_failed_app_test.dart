import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:modak/presentation/startup/connection_failed_app.dart';

void main() {
  testWidgets('다시 시도가 실패하면 버튼이 돌아온다', (tester) async {
    var attempts = 0;
    final pending = Completer<bool>();
    await tester.pumpWidget(
      ConnectionFailedApp(
        onRetry: () {
          attempts++;
          return pending.future;
        },
      ),
    );

    expect(find.text('연결할 수 없어요'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    await tester.pump();
    expect(attempts, 1);
    // 기다리는 동안은 다시 누를 수 없다(라벨 대신 로딩 표시).
    expect(find.text('다시 시도'), findsNothing);

    pending.complete(false);
    await tester.pumpAndSettle();
    expect(find.text('다시 시도'), findsOneWidget);
  });
}
