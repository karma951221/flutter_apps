import 'dart:convert';

import 'package:core/core.dart';

/// `(시각 desc, id desc)` 커서의 마지막 항목(아키텍처 §3-1). 모닥 찾기는 `created_at`,
/// 채팅은 `created_at`, 지난 불 지피기는 `starts_at` 을 [at] 으로 쓴다.
///
/// 바깥 계층에는 [encode] 한 불투명 문자열(`CursorPage.nextCursor`)로만 나간다.
/// 시각은 마이크로초까지 UTC 로 보존한다 — Postgres timestamptz 가 마이크로초라
/// 밀리초로 자르면 같은 밀리초 안의 행이 건너뛰어지거나 겹친다(pawlog `WalkPostCursor`).
class KeysetCursor {
  KeysetCursor({required DateTime at, required this.id}) : at = at.toUtc();

  final DateTime at;
  final String id;

  static const _separator = '|';

  String encode() =>
      base64Url.encode(utf8.encode('${at.toIso8601String()}$_separator$id'));

  /// 깨진 커서는 [invalidCode] 를 담은 [Failure] 를 던진다.
  static KeysetCursor? decode(
    String? encoded, {
    FailureCode invalidCode = FailureCode.feedCursorInvalid,
  }) {
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final raw = utf8.decode(base64Url.decode(encoded));
      final parts = raw.split(_separator);
      if (parts.length != 2 || parts[1].isEmpty) {
        throw const FormatException('커서 형식이 아닙니다');
      }
      return KeysetCursor(at: DateTime.parse(parts[0]), id: parts[1]);
    } on FormatException {
      throw Failure.validation(
        message: '잘못된 커서입니다',
        field: 'cursor',
        failureCode: invalidCode,
      );
    }
  }

  /// PostgREST `or` 필터 — 이 항목보다 뒤(더 오래된 쪽)만.
  String olderThanFilter(String column) {
    final value = at.toIso8601String();
    return '$column.lt.$value,and($column.eq.$value,id.lt.$id)';
  }

  /// [limit] + 1 개를 읽은 [rows] 로 페이지를 만든다(COUNT 없이 다음 페이지 판정).
  /// 다음 커서는 실제로 돌려주는 마지막 항목으로 만든다.
  static CursorPage<T> page<T>(
    List<Map<String, dynamic>> rows, {
    required int limit,
    required T Function(Map<String, dynamic> row) map,
    required KeysetCursor Function(T item) cursorOf,
  }) {
    final hasMore = rows.length > limit;
    final items = (hasMore ? rows.sublist(0, limit) : rows).map(map).toList();
    return CursorPage(
      items: items,
      nextCursor: hasMore && items.isNotEmpty
          ? cursorOf(items.last).encode()
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KeysetCursor && other.at == at && other.id == id;

  @override
  int get hashCode => Object.hash(at, id);

  @override
  String toString() => 'KeysetCursor($at, $id)';
}
