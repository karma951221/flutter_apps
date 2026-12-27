import 'package:flutter/material.dart';

import '../../../../domain/gift/ledger/entity/event_type.dart';

/// 유형 행 앞의 아이콘. 만든 유형은 모두 이름표다.
IconData eventTypeIcon(EventType type) => switch (type.id) {
  BuiltinEventTypes.wedding => Icons.favorite_outline,
  BuiltinEventTypes.funeral => Icons.local_florist_outlined,
  BuiltinEventTypes.birthday => Icons.cake_outlined,
  BuiltinEventTypes.firstBirthday => Icons.child_care_outlined,
  BuiltinEventTypes.holiday => Icons.celebration_outlined,
  BuiltinEventTypes.other => Icons.more_horiz,
  _ => Icons.label_outline,
};
