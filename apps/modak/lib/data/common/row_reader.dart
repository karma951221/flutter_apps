/// 보기 행(`Map<String, dynamic>`)을 읽는 작은 도우미. 시각은 UTC 문자열을 현지 시각으로 바꾼다.
extension RowReader on Map<String, dynamic> {
  String str(String key) => this[key] as String;

  String? strOrNull(String key) => this[key] as String?;

  int integer(String key) => (this[key] as num).toInt();

  int? intOrNull(String key) => (this[key] as num?)?.toInt();

  bool flag(String key) => this[key] as bool? ?? false;

  DateTime time(String key) => DateTime.parse(this[key] as String).toLocal();

  DateTime? timeOrNull(String key) {
    final raw = this[key] as String?;
    return raw == null ? null : DateTime.parse(raw).toLocal();
  }

  List<String> strings(String key) => [
    for (final value in this[key] as List? ?? const []) value as String,
  ];
}
