import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/entity/image_draft.dart';

part 'cover_change.freezed.dart';

/// 모닥을 저장할 때 대표사진을 어떻게 할지.
@freezed
sealed class CoverChange with _$CoverChange {
  /// 그대로 둔다.
  const factory CoverChange.keep() = CoverKeep;

  /// 지운다 — 저장이 성공하면 이전 파일도 지운다.
  const factory CoverChange.remove() = CoverRemove;

  /// 새 사진으로 바꾼다 — 올린 뒤 저장하고, 성공하면 이전 파일을, 실패하면 새 파일을 지운다.
  const factory CoverChange.replace(ImageDraft image) = CoverReplace;
}
