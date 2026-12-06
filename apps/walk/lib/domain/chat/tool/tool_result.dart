import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../schedule/entity/schedule_event.dart';
import '../../schedule/entity/todo_item.dart';
import 'tool_summary.dart';

part 'tool_result.freezed.dart';

/// tool_result 에 붙는 이미지 한 장. 본문(bytes)은 toString 에 찍지 않는다.
@Freezed(toStringOverride: false)
class ToolImage with _$ToolImage {
  @override
  final String mediaType;
  @override
  final Uint8List bytes;

  const ToolImage({required this.mediaType, required this.bytes});

  @override
  String toString() =>
      'ToolImage(mediaType: $mediaType, length: ${bytes.length})';
}

/// tool_result 에 붙는 PDF 한 건. 이름 · 본문(bytes)은 toString 에 찍지 않는다.
@Freezed(toStringOverride: false)
class ToolDocument with _$ToolDocument {
  @override
  final String name;
  @override
  final Uint8List bytes;

  const ToolDocument({required this.name, required this.bytes});

  @override
  String toString() => 'ToolDocument(length: ${bytes.length})';
}

/// 도구 한 번의 결과.
@freezed
class ToolResult with _$ToolResult {
  /// tool_result 의 text 내용.
  @override
  final String json;

  /// tool_result 에 이미지 블록으로 붙는다.
  @override
  final List<ToolImage> images;

  /// tool_result 에 PDF 블록으로 붙는다.
  @override
  final List<ToolDocument> documents;

  /// 이 결과에 나온 일기 id(인용 칩 후보).
  @override
  final List<String> entryIds;
  @override
  final bool isError;

  /// 진행 줄에 쓰는 결과 개수. 없으면 null.
  @override
  final ToolSummary? summary;

  /// fill_event_form 이 채운 일정 작성 내용. 세션이 화면에 넘기고, 모델에는 [json] 만 간다.
  @override
  final EventContent? eventForm;

  /// fill_todo_form 이 채운 할 일. 세션이 화면에 넘기고, 모델에는 [json] 만 간다.
  @override
  final List<TodoDraft>? todoForm;

  const ToolResult({
    required this.json,
    this.images = const [],
    this.documents = const [],
    this.entryIds = const [],
    this.isError = false,
    this.summary,
    this.eventForm,
    this.todoForm,
  });

  /// json(메모 본문 · 일기 글)과 entryIds · 일정 · 할 일 내용은 찍지 않는다.
  @override
  String toString() =>
      'ToolResult(jsonLength: ${json.length}, images: ${images.length}, '
      'documents: ${documents.length}, '
      'entryIds: ${entryIds.length}, isError: $isError, '
      'kind: ${summary?.kind.name}, eventForm: ${eventForm != null}, '
      'todoForm: ${todoForm?.length})';
}
