import 'package:freezed_annotation/freezed_annotation.dart';

part 'persona_trait.freezed.dart';

/// "AI가 아는 나" 항목의 분류. 이름은 저장 · 학습 요청에 그대로 쓴다.
enum PersonaCategory {
  /// 답 방식(길이 · 형식).
  style,

  /// 취향.
  taste,

  /// 판단 기준.
  decision,

  /// 피하기.
  avoid;

  String get promptLabel => switch (this) {
    style => '답 방식',
    taste => '취향',
    decision => '판단 기준',
    avoid => '피하기',
  };

  static PersonaCategory? parse(Object? raw) {
    for (final c in values) {
      if (c.name == raw) return c;
    }
    return null;
  }
}

/// 강도(확신도) 범위.
const minPersonaStrength = 1;
const maxPersonaStrength = 5;

/// 답에 싣는 effective 강도의 문턱(사용자 결정 2026-12-19 — 두 번 이상 확인된 것만).
const personaPromptThreshold = 2;

/// 이만큼 다시 확인되지 않을 때마다 강도 −1(사용자 결정 — 성향은 바뀐다).
const personaDecayDays = 60;

/// 프로필 항목 수 상한.
const maxPersonaTraits = 30;

/// 항목 글의 최대 글자(코드 포인트) 수.
const maxPersonaTraitChars = 80;

/// "AI가 아는 나"의 한 항목. 대화와 답 피드백에서 배운다. 사용자는 보고 지우기만 한다.
///
/// [strength] 는 저장된 확신도(1~5)이고, 답 · 화면에는 [effectiveStrength] 를 쓴다 —
/// [lastSeenAt] 에서 [personaDecayDays] 일이 지날 때마다 1씩 낮다.
/// [evidenceCount] 는 이 항목에 쓰인 신호의 누적 수(화면 표시용, 내려가지 않는다).
///
/// `toString` 은 글을 담지 않는다.
@freezed
class PersonaTrait with _$PersonaTrait {
  @override
  final int id;
  @override
  final PersonaCategory category;
  @override
  final String text;
  @override
  final int strength;
  @override
  final int evidenceCount;
  @override
  final DateTime createdAt;
  @override
  final DateTime lastSeenAt;

  const PersonaTrait({
    required this.id,
    required this.category,
    required this.text,
    required this.strength,
    required this.evidenceCount,
    required this.createdAt,
    required this.lastSeenAt,
  });

  /// [now] 시점의 강도. 0 이하면 사라질 항목이다.
  int effectiveStrength(DateTime now) =>
      decayedStrength(strength, lastSeenAt, now);

  @override
  String toString() =>
      'PersonaTrait(id: $id, ${category.name}, strength: $strength)';
}

/// [strength] 를 [lastSeenAt] 부터 [now] 까지의 경과로 낮춘 값.
int decayedStrength(int strength, DateTime lastSeenAt, DateTime now) {
  final days = now.difference(lastSeenAt).inDays;
  if (days <= 0) return strength;
  return strength - days ~/ personaDecayDays;
}

/// 새 항목 · 고친 항목의 글.
typedef PersonaTraitDraft = ({PersonaCategory category, String text});

/// 항목 글 정리 — 줄바꿈 · 연속 빈칸을 빈칸 하나로, 앞뒤 trim, 글자 수 상한.
String normalizePersonaText(String raw) {
  final line = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  final runes = line.runes;
  if (runes.length <= maxPersonaTraitChars) return line;
  return String.fromCharCodes(runes.take(maxPersonaTraitChars)).trim();
}

final _spaces = RegExp(r'\s+');
final _punct = RegExp(r'[.,·!?~。、]+$');

/// 같은 항목인지 비교하는 키 — 공백 · 대소문자 · 끝 문장부호를 무시한다.
String personaTextKey(String text) => text
    .trim()
    .replaceAll(_spaces, ' ')
    .replaceAll(_punct, '')
    .trim()
    .toLowerCase();
