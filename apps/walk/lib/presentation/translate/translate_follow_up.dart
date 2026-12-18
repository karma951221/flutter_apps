import 'dart:async';
import 'dart:convert';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../domain/translate/translate_photo_store.dart';
import '../../domain/translate/translation.dart';
import '../../domain/translate/translation_digest.dart';
import '../../domain/translate/translation_repository.dart';
import '../chat/attachment/chat_file_picker.dart';
import '../chat/chat_open_requests.dart';

/// 이어서 묻기에 붙이는 사진의 긴 변(D10a).
const followUpPhotoMaxSide = 1024;

/// [이어서 묻기](설계 §8) — 번역 결과 글을 텍스트 파일로 담은 새 물어보기 대화를 연다.
///
/// 사진은 기본으로 보내지 않는다(D10a) — 첫 화면의 "사진 붙이기" 칩을 누를 때만 1024px 로 줄여 한 번 담는다.
/// 첫 질문을 보내 대화가 생기면 번역 기록에 이어 둔다(결과 화면의 "대화 열기").
Future<void> startTranslateFollowUp(BuildContext context, Translation t) async {
  final l10n = AppLocalizations.of(context);
  final picker = getIt<ChatFilePicker>();
  final folder = 'translate-${t.id}';
  final digest = await picker.stage(
    folder,
    '${l10n.walkTranslateFollowUpFile}.txt',
    utf8.encode(TranslationDigest.of(t)),
  );
  final menu = t.kind != TranslationKind.text && t.items.isNotEmpty;
  final repository = getIt<TranslationRepository>();
  getIt<ChatOpenRequests>().seed(
    ChatSeed(
      files: [digest],
      questions: menu
          ? [
              l10n.walkTranslateAskNotSpicy,
              l10n.walkTranslateAskCilantro,
              l10n.walkTranslateAskCombo,
            ]
          : [l10n.walkTranslateAskExplain],
      offerLabel: l10n.walkTranslateAttachPhoto,
      offer: () async {
        try {
          final bytes = await getIt<TranslatePhotoStore>().shrink(
            t.photoPath,
            maxSide: followUpPhotoMaxSide,
          );
          return picker.stage(folder, 'photo.jpg', bytes);
        } on Object {
          return null;
        }
      },
      onConversation: (id) => unawaited(
        repository.setConversation(t.id, id).catchError((Object _) {}),
      ),
    ),
  );
}

/// 이어 묻던 대화를 연다(결과 화면의 "대화 열기").
void openTranslateConversation(String conversationId) =>
    getIt<ChatOpenRequests>().open(conversationId, switchTab: true);
