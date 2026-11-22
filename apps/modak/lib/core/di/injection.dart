import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

/// 모닥의 DI 조립. Supabase 초기화가 성공한 **뒤에만** 부른다 — core 의
/// `CorePackageModule` 이 `SupabaseClient` 를 `Supabase.instance.client` 로 등록하고,
/// 저장소가 모두 그 클라이언트를 쓰기 때문이다(pawlog 와 달리 "쓸 수 없음" 대역이 없다).
@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
  externalPackageModulesBefore: [ExternalModule(CorePackageModule)],
)
Future<void> configureDependencies() async {
  await getIt.init();
}
