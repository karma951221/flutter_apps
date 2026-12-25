/// 마지막에 쓴 행사 유형. 다음 기록은 이 유형으로 시작한다.
abstract interface class LastEventTypeStore {
  /// 적은 적이 없으면 null. 그사이 지워진 유형일 수 있다.
  String? get lastTypeId;
  Future<void> setLastTypeId(String typeId);
}
