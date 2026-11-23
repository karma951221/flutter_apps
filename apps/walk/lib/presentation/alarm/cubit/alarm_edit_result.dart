import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/alarm/usecase/alarm_use_case.dart';
import 'alarm_save_result.dart';

part 'alarm_edit_result.freezed.dart';

/// 편집 화면이 닫히며 돌려주는 것. 목록이 이것으로 스낵바를 띄운다.
/// 그냥 닫았거나 알릴 것이 없으면(저장했지만 울릴 회차 없음) 결과 자체가 null 이다.
@freezed
sealed class AlarmEditResult with _$AlarmEditResult {
  const factory AlarmEditResult.saved(AlarmSaveResult result) = AlarmEditSaved;

  /// 지웠다. [deleted] 로 되돌린다.
  const factory AlarmEditResult.deleted(DeletedAlarm deleted) = AlarmEditDeleted;
}
