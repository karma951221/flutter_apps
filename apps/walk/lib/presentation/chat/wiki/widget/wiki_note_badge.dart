import 'package:l10n/l10n.dart';

import '../../../../domain/chat/entity/wiki_note.dart';

/// 메모 줄 앞에 붙이는 표시 — '고정 · '(내 취향 프로필) · '자동 · '(자동 기억), 둘 다 아니면 빈 글.
/// 프로필도 자동으로 만들지만 고정만 보인다.
String wikiNoteBadge(AppLocalizations l10n, WikiNote note) {
  if (note.pinned) return '${l10n.walkChatWikiPinnedBadge} · ';
  if (note.autoMemory) return '${l10n.walkChatWikiAutoBadge} · ';
  return '';
}
