import 'package:freezed_annotation/freezed_annotation.dart';

part 'translation.freezed.dart';

/// 사진 위 번역할 영역. 0~1 비율(EXIF 회전을 굽은 뒤의 사진 기준).
@freezed
class TranslateRect with _$TranslateRect {
  @override
  final double left;
  @override
  final double top;
  @override
  final double right;
  @override
  final double bottom;

  const TranslateRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  /// 사진 전체.
  static const full = TranslateRect(left: 0, top: 0, right: 1, bottom: 1);

  /// 0~1 로 자르고, 뒤집힌 변을 바로잡고, 너무 작으면 [minSide] 까지 넓힌다.
  TranslateRect normalized({double minSide = 0.05}) {
    double clamp(double v) => v.clamp(0.0, 1.0);
    var l = clamp(left < right ? left : right);
    var r = clamp(left < right ? right : left);
    var t = clamp(top < bottom ? top : bottom);
    var b = clamp(top < bottom ? bottom : top);
    if (r - l < minSide) {
      r = clamp(l + minSide);
      l = clamp(r - minSide);
    }
    if (b - t < minSide) {
      b = clamp(t + minSide);
      t = clamp(b - minSide);
    }
    return TranslateRect(left: l, top: t, right: r, bottom: b);
  }

  /// 저장용 `l,t,r,b`.
  String encode() =>
      [left, top, right, bottom].map((v) => v.toStringAsFixed(4)).join(',');

  /// [encode] 의 반대. 깨졌으면 [full].
  static TranslateRect decode(String? text) {
    final parts = text?.split(',').map(double.tryParse).toList();
    if (parts == null || parts.length != 4 || parts.contains(null)) return full;
    return TranslateRect(
      left: parts[0]!,
      top: parts[1]!,
      right: parts[2]!,
      bottom: parts[3]!,
    ).normalized();
  }
}

/// 번역 한 건의 상태(설계 §5 끝 판정 표).
enum TranslationStatus {
  /// 받는 중. 앱이 죽어 남은 것은 다음 시작 때 [failed] 로 바꾼다.
  streaming,

  /// 항목 · 글이 하나 이상 오고 끝 줄까지 왔다.
  done,

  /// 받은 것은 있으나 끊겼다 — 출력 상한 · 끝 줄 없음 · 거절 · 취소.
  partial,

  /// 이미 대상 언어다.
  same,

  /// 읽을 글자가 없다.
  none,

  /// 아무것도 못 받았다 — 오류 · 시간 초과 · 키 · 거절.
  failed,
}

/// 모델이 판단한 글의 종류.
enum TranslationKind { menu, text, mixed }

/// 번역 결과 한 줄. 사진 속 글을 담으므로 생성 toString 을 끈다.
@Freezed(toStringOverride: false)
sealed class TranslationLine with _$TranslationLine {
  /// 메뉴 항목.
  const factory TranslationLine.item({
    required String orig,
    required String tr,
    @Default('') String reading,
    @Default('') String desc,
    @Default('') String price,
  }) = TranslationItem;

  /// 안내문 · 표지 같은 그 밖의 글.
  const factory TranslationLine.text({
    required String orig,
    required String tr,
  }) = TranslationText;

  /// 메뉴 안 소제목.
  const factory TranslationLine.section({
    required String orig,
    @Default('') String tr,
  }) = TranslationSection;
}

/// 번역 한 건 — 사진 · 영역 · 결과 줄.
///
/// 사진 속 글을 담으므로 toString 은 id · 상태 · 개수만.
@Freezed(toStringOverride: false)
class Translation with _$Translation {
  @override
  final String id;
  @override
  final DateTime createdAt;

  /// 앱 폴더 안 사진 사본의 절대 경로.
  @override
  final String photoPath;
  @override
  final TranslateRect rect;

  /// 대상 언어 코드(BCP-47).
  @override
  final String targetLang;

  /// 부른 모델 id.
  @override
  final String model;
  @override
  final TranslationStatus status;

  /// 모델이 판단한 원문 언어(BCP-47). 아직 모르면 null.
  @override
  final String? srcLang;
  @override
  final TranslationKind? kind;

  /// 가게 · 메뉴 이름(원문).
  @override
  final String title;

  /// 가격 통화 추정(ISO 4217). v1 은 보이지 않는다.
  @override
  final String currency;

  /// 모델의 끝 메모 · 글자 없음 사유.
  @override
  final String note;

  /// 이어서 묻기로 연 물어보기 대화. 첫 질문을 보낸 뒤 생긴다.
  @override
  final String? conversationId;
  @override
  final List<TranslationLine> lines;

  const Translation({
    required this.id,
    required this.createdAt,
    required this.photoPath,
    required this.rect,
    required this.targetLang,
    required this.model,
    required this.status,
    this.srcLang,
    this.kind,
    this.title = '',
    this.currency = '',
    this.note = '',
    this.conversationId,
    this.lines = const [],
  });

  List<TranslationItem> get items =>
      lines.whereType<TranslationItem>().toList();

  @override
  String toString() =>
      'Translation(id: $id, status: $status, lines: ${lines.length})';
}
