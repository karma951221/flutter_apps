/// 모닥 안 역할 — 모닥지기(owner, 모닥마다 하나) · 멤버(groups 결정 3).
enum GroupRole {
  owner('owner'),
  member('member');

  const GroupRole(this.wire);

  /// 서버의 `role` 값.
  final String wire;

  /// 모르는 값은 null — 한 행 때문에 목록 전체가 실패하지 않게 한다.
  static GroupRole? fromWire(String? value) {
    for (final role in values) {
      if (role.wire == value) return role;
    }
    return null;
  }
}
