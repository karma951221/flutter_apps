import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import 'timeout_http_client.dart';

/// 요청 한 번의 시간 제한. 넘으면 네트워크 실패로 안내한다.
const modakRequestTimeout = Duration(seconds: 10);

/// 사용자가 기다리는 동작 하나(목록 읽기 · 가입 · 보내기)의 전체 시간 제한.
/// 요청 앞에 세션 갱신이 붙어도 이 안에 오류를 보인다(pawlog `socialCallDeadline` 과 같은 값).
const modakCallDeadline = Duration(seconds: 12);

/// Supabase 를 초기화한다. 실패하면 null — 던지지 않는다.
///
/// pawlog 와 달리 모닥은 서버 없이 할 수 있는 게 없다(기획서 §4). null 이면 bootstrap 이
/// "연결할 수 없어요 · 다시 시도" 화면을 띄운다. [connect] 는 테스트가 실패를 흉내 내려고 바꾼다.
Future<SupabaseClient?> initializeSupabase({
  Future<SupabaseClient> Function() connect = connectSupabase,
}) async {
  try {
    return await connect();
  } catch (error) {
    debugPrint('modak supabase init failed: $error');
    return null;
  }
}

/// pawlog `connectSupabase` 와 같은 설정 — 세션은 Keychain · Keystore 에, 요청마다
/// [modakRequestTimeout], postgrest 읽기 재시도는 끈다(게이트웨이도 요청마다 끈다).
///
/// 다시 시도할 때 이미 초기화됐으면 그 클라이언트를 그대로 쓴다 — 두 번 초기화하지 않는다.
Future<SupabaseClient> connectSupabase() async {
  if (Supabase.instance.isInitialized) return Supabase.instance.client;
  final supabase = await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
    debug: kDebugMode,
    httpClient: TimeoutHttpClient(http.Client(), modakRequestTimeout),
    postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
    authOptions: const FlutterAuthClientOptions(
      localStorage: SecureSupabaseStorage(
        FlutterSecureStorage(
          iOptions: IOSOptions(
            accessibility: KeychainAccessibility.first_unlock,
          ),
        ),
      ),
    ),
  );
  return supabase.client;
}
