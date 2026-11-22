import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// 스플래시를 끝까지 본 적이 있는지(브랜드 §스플래시: 첫 실행 ~2.5초, 그다음부터 ~1초).
abstract interface class SplashSeenStore {
  Future<bool> hasSeen();

  Future<void> markSeen();
}

/// 기기 저장소에 한 줄 남긴다. 읽기 · 쓰기가 실패하면 처음 보는 것으로 친다(길게 보여줄 뿐이다).
@LazySingleton(as: SplashSeenStore)
class SecureSplashSeenStore implements SplashSeenStore {
  SecureSplashSeenStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _key = 'modak.splash_seen';

  @override
  Future<bool> hasSeen() async {
    try {
      return await _storage.read(key: _key) == '1';
    } on Object {
      return false;
    }
  }

  @override
  Future<void> markSeen() async {
    try {
      await _storage.write(key: _key, value: '1');
    } on Object {
      // 다음에도 길게 보일 뿐이라 삼킨다.
    }
  }
}
