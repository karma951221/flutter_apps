import 'package:flutter_test/flutter_test.dart';
import 'package:modak/core/supabase/supabase_initializer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('초기화가 성공하면 클라이언트를 돌려준다', () async {
    final client = SupabaseClient('http://127.0.0.1:54321', 'key');
    addTearDown(client.dispose);

    expect(await initializeSupabase(connect: () async => client), same(client));
  });

  test('초기화가 던지면 null — 다시 시도 화면으로 간다', () async {
    expect(
      await initializeSupabase(connect: () async => throw Exception('down')),
      isNull,
    );
  });
}
