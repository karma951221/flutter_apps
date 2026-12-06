import 'package:freezed_annotation/freezed_annotation.dart';

part 'tool_summary.freezed.dart';

/// 진행 줄 라벨에 쓰는 도구 종류. 알 수 없는 이름은 other.
enum ChatToolKind {
  searchDiary,
  viewPhotos,
  diaryIndex,
  dailySteps,
  wakeRecords,

  /// visited_places
  visitedPlaces,

  /// frequent_places
  frequentPlaces,

  /// list_alarms
  alarms,

  /// weather_forecast
  weather,

  /// read_wiki
  wiki,

  /// search_chats — 지난 대화 찾기.
  searchChats,

  /// list_files
  listFiles,

  /// read_file
  readFile,

  /// write_file
  writeFile,

  /// edit_file
  editFile,

  /// delete_file
  deleteFile,

  /// generate_image — 그림 만들기(OpenAI).
  generateImage,

  /// `fill_<기능>_form` — "AI로 채우기" 폼(`AiFillForm`, 일정 등). 할 일(fill_todo_form)은 아직 따로.
  fillForm,

  /// fill_todo_form — 할 일 확인 시트 채우기.
  todoForm,

  /// 벤더 서버의 웹 검색(web_search). 세션이 실행하지 않고 결과 개수도 없다.
  webSearch,
  other,
}

ChatToolKind chatToolKindOf(String name) => switch (name) {
  'search_diary' => ChatToolKind.searchDiary,
  'view_entry_photos' => ChatToolKind.viewPhotos,
  'list_diary_index' => ChatToolKind.diaryIndex,
  'daily_steps' => ChatToolKind.dailySteps,
  'wake_records' => ChatToolKind.wakeRecords,
  'visited_places' => ChatToolKind.visitedPlaces,
  'frequent_places' => ChatToolKind.frequentPlaces,
  'list_alarms' => ChatToolKind.alarms,
  'weather_forecast' => ChatToolKind.weather,
  'read_wiki' => ChatToolKind.wiki,
  'search_chats' => ChatToolKind.searchChats,
  'list_files' => ChatToolKind.listFiles,
  'read_file' => ChatToolKind.readFile,
  'write_file' => ChatToolKind.writeFile,
  'edit_file' => ChatToolKind.editFile,
  'delete_file' => ChatToolKind.deleteFile,
  'generate_image' => ChatToolKind.generateImage,
  'fill_todo_form' => ChatToolKind.todoForm,
  'web_search' => ChatToolKind.webSearch,
  _ when isFillFormName(name) => ChatToolKind.fillForm,
  _ => ChatToolKind.other,
};

/// "AI로 채우기" 도구 이름 꼴(`fill_<기능>_form`)인가. 등록 목록을 보지 않고 이름으로만 가린다.
bool isFillFormName(String name) =>
    name.length > 'fill__form'.length &&
    name.startsWith('fill_') &&
    name.endsWith('_form');

/// 도구 입력에서 라벨용으로 꺼낸 것만. 잘못된 날짜는 null.
/// toString 은 kind · 날짜 유무만 — 검색어(query) · 파일 이름(name)은 찍지 않는다.
@freezed
class ToolInputSummary with _$ToolInputSummary {
  @override
  final ChatToolKind kind;
  @override
  final DateTime? from;
  @override
  final DateTime? to;

  /// search_diary · web_search 의 query(앞뒤 trim, 20자 넘으면 20자 + '…').
  @override
  final String? query;

  /// read_file · 쓰기 도구의 파일 이름(path 마지막 부분, 20자 넘으면 20자 + '…').
  @override
  final String? name;

  const ToolInputSummary({
    required this.kind,
    this.from,
    this.to,
    this.query,
    this.name,
  });

  @override
  String toString() => 'ToolInputSummary($kind, range: ${from != null})';
}

/// 결과 개수(Q6 — 개수만). 오류 결과면 count 0 · isError.
/// 사용자가 쓰기를 거절했으면 isError 와 함께 [declined].
@freezed
class ToolSummary with _$ToolSummary {
  @override
  final ChatToolKind kind;
  @override
  final int count;
  @override
  final bool isError;
  @override
  final bool declined;

  const ToolSummary({
    required this.kind,
    required this.count,
    this.isError = false,
    this.declined = false,
  });
}
