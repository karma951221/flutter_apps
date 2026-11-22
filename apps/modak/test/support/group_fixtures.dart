import 'package:modak/domain/event/entity/modak_event.dart';
import 'package:modak/domain/group/entity/group.dart';
import 'package:modak/domain/group/entity/group_role.dart';

/// 화면 · Cubit 시험용 모닥.
Group testGroup({
  String id = 'g1',
  String name = '망원 보드게임',
  String? description = '주말마다 보드게임',
  bool isMember = false,
  GroupRole? myRole,
  int memberCount = 3,
  int memberLimit = 30,
  bool isClosed = false,
  String? coverPath,
}) => Group(
  id: id,
  name: name,
  description: description,
  interestSlug: 'boardgame',
  interestLabel: '보드게임',
  region: '망원동',
  coverPath: coverPath,
  memberLimit: memberLimit,
  memberCount: memberCount,
  isMember: isMember || myRole != null,
  myRole: myRole,
  ownerNickname: '모닥지기',
  isClosed: isClosed,
  createdAt: DateTime.utc(2026, 11, 1),
);

/// 화면 · Cubit 시험용 불.
ModakEvent testEvent({
  String id = 'e1',
  String groupId = 'g1',
  String title = '토요일 보드게임',
  DateTime? startsAt,
  bool isCanceled = false,
}) => ModakEvent(
  id: id,
  groupId: groupId,
  title: title,
  startsAt: startsAt ?? DateTime.utc(2026, 11, 29, 10),
  place: '망원역 카페',
  attendeeCount: 2,
  attendingByMe: false,
  isCanceled: isCanceled,
);
