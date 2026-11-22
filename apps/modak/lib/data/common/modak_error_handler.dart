import 'package:core/core.dart';

import 'modak_error_mapper.dart';

/// 사용자가 기다리는 동작 하나(목록 읽기 · 가입 · 보내기)의 전체 시간 제한. 요청마다 걸린
/// 제한(`TimeoutHttpClient`)에 SDK 가 붙이는 세션 갱신이 더해져도 이 안에 오류를 보인다
/// (pawlog `socialCallDeadline` 과 같은 값). 넘으면 `TimeoutException` → 네트워크 실패.
const modakCallDeadline = Duration(seconds: 12);

/// 모닥 저장소의 예외를 [Result] 로 바꾼다 — core `RepositoryErrorHandler` 와 같은 모양에
/// 모닥 서버 코드([ModakErrorMapper])와 시간 제한을 더했다.
mixin ModakErrorHandler {
  /// 테스트가 줄인다.
  Duration get deadline => modakCallDeadline;

  Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action().timeout(deadline));
    } catch (error) {
      return Err(ModakErrorMapper.map(error));
    }
  }
}
