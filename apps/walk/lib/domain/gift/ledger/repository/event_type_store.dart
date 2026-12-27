import '../entity/event_type.dart';

/// 행사 유형 목록. 순서가 보이는 순서다. 정한 적이 없으면 기본 유형([EventType.presets])이다.
abstract interface class EventTypeStore {
  List<EventType> load();

  /// 목록을 통째로 바꾼다. 쓰지 못하면 던진다.
  Future<void> save(List<EventType> types);

  /// [save] 마다 알린다.
  Stream<void> get changes;
}
