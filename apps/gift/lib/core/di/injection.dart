import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

/// 선물장부의 DI 조립. `CorePackageModule` 은 Clock · IdGenerator · SharedPreferences 때문에
/// 넣는다. 거기 든 `SupabaseClient` 는 꺼낼 때 만들어지므로 **꺼내 쓰지 않는다** — 이 앱은 백엔드가 없다.
@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
  externalPackageModulesBefore: [ExternalModule(CorePackageModule)],
)
Future<void> configureDependencies() async {
  await getIt.init();
}
