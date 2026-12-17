import '../../chat/chat_vendor.dart';
import '../draft/draft_style.dart';
import '../entity/trash_retention.dart';

/// 일기 화면 설정. 읽기는 동기, 저장된 값이 깨졌으면 기본값.
abstract interface class DiaryPreferences {
  /// 기본 [TrashRetention.fallback](7일).
  TrashRetention get trashRetention;
  Future<void> setTrashRetention(TrashRetention v);

  /// 자동 초안의 기본 문체. 기본 [DraftStyle.fallback](일기체).
  DraftStyle get draftStyle;
  Future<void> setDraftStyle(DraftStyle v);

  /// 사진 보여 주기(작성 화면 도구줄 · 일기 설정이 같이 쓴다). 마지막 선택을 기억한다. 기본 false.
  bool get draftIncludePhotos;
  Future<void> setDraftIncludePhotos(bool v);

  /// 해시태그 자동 달기 — 초안이 글에 맞는 태그를 함께 붙인다. 기본 true.
  bool get draftAutoTags;
  Future<void> setDraftAutoTags(bool v);

  /// 저장할 때 AI 스토리 고르기를 껐는가(일기 설정 · 첫 동의에서 '안 함'). 기본 false.
  bool get storyAiOff;
  Future<void> setStoryAiOff(bool v);

  /// AI 스토리 고르기의 전송에 동의한 벤더. 없으면 null.
  ChatVendor? get storyAiVendor;
  Future<void> setStoryAiVendor(ChatVendor v);

  /// 위치 자동 기록 — 새 기록에 지금 위치(권한이 이미 허용됐을 때만) · 첫 사진의 촬영 위치를 붙인다(스펙 2026-12-17).
  /// 기본 true. 백업에 담긴다.
  bool get autoLocation;
  Future<void> setAutoLocation(bool v);

  /// 업그레이드 뒤 장소 묶음 채우기(`DiaryRepository.backfillSpots`)를 끝냈는가. 기본 false.
  /// 백업에 담지 않는다 — 장소 묶음이 없는 예전 백업을 복원하면 일기 영역이 지운다.
  bool get spotsBackfilled;
  Future<void> setSpotsBackfilled(bool v);
}
