import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/auth/supabase_auth_gateway.dart';
import '../../data/chat/supabase_chat_gateway.dart';
import '../../data/event/supabase_event_gateway.dart';
import '../../data/group/supabase_group_gateway.dart';
import '../../data/profile/supabase_profile_gateway.dart';
import '../../data/safety/supabase_safety_gateway.dart';

/// 게이트웨이 등록. `SupabaseClient` 는 core `CorePackageModule` 이 등록한다(초기화 뒤에만
/// DI 를 조립하므로 늘 있다). 저장소는 각자 `@LazySingleton(as:)` 로 등록된다.
@module
abstract class RegisterModule {
  @lazySingleton
  SupabaseAuthGateway authGateway(SupabaseClient client) =>
      SupabaseClientAuthGateway(client);

  @lazySingleton
  SupabaseProfileGateway profileGateway(SupabaseClient client) =>
      SupabaseClientProfileGateway(client);

  @lazySingleton
  SupabaseGroupGateway groupGateway(SupabaseClient client) =>
      SupabaseClientGroupGateway(client);

  @lazySingleton
  SupabaseChatGateway chatGateway(SupabaseClient client) =>
      SupabaseClientChatGateway(client);

  @lazySingleton
  SupabaseEventGateway eventGateway(SupabaseClient client) =>
      SupabaseClientEventGateway(client);

  @lazySingleton
  SupabaseSafetyGateway safetyGateway(SupabaseClient client) =>
      SupabaseClientSafetyGateway(client);
}
