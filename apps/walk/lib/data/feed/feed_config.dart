/// 피드 서버 접속 설정. `--dart-define-from-file=config/feed.json` 으로 주입한다.
/// 주소 기본값은 안드로이드 에뮬레이터에서 본 맥의 로컬 Supabase, 키는 기본 없음.
class FeedConfig {
  final Uri? baseUrl;
  final String? anonKey;

  const FeedConfig({this.baseUrl, this.anonKey});

  factory FeedConfig.fromEnvironment() => FeedConfig.parse(
    url: const String.fromEnvironment(
      'FEED_SUPABASE_URL',
      defaultValue: 'http://10.0.2.2:54321',
    ),
    anonKey: const String.fromEnvironment('FEED_SUPABASE_ANON_KEY'),
  );

  factory FeedConfig.parse({String? url, String? anonKey}) {
    final u = url?.trim() ?? '';
    final k = anonKey?.trim() ?? '';
    return FeedConfig(
      baseUrl: u.isEmpty ? null : Uri.tryParse(u),
      anonKey: k.isEmpty ? null : k,
    );
  }

  bool get isConfigured {
    final u = baseUrl;
    if (u == null || anonKey == null) return false;
    // scheme 없는 주소(localhost:54321)는 dart:io 가 ArgumentError 를 던진다.
    return (u.scheme == 'http' || u.scheme == 'https') && u.host.isNotEmpty;
  }
}
