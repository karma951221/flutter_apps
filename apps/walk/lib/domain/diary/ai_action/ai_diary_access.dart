import 'package:injectable/injectable.dart';

/// AI 모드가 일기를 읽고 쓸 수 있는가 — 일기 잠금이 풀려 있을 때만. 셸이 잠금 상태를 따라 채운다.
///
/// 물어보기 탭은 잠금 게이트 안에 있어 잠긴 동안 화면이 없지만, AI 모드 입력 줄은 어느 탭에나 떠서
/// 따로 막아야 한다. 모르면(셸이 아직 채우지 않음) 잠긴 것으로 본다.
@lazySingleton
class AiDiaryAccess {
  bool unlocked = false;
}
