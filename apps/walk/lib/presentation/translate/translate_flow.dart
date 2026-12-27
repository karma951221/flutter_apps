import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../domain/diary/entity/entry_media.dart';
import '../../domain/translate/translator.dart';
import '../chat/widget/chat_vendor_icon.dart';
import '../diary/media_picker.dart';
import '../gallery/gallery_picker_page.dart';
import 'page/translate_crop_page.dart';
import 'page/translation_result_page.dart';

/// 찍기(또는 앨범) → 영역 고르기 → 번역 시작 → 결과 화면(설계 §3 · D1).
///
/// 처음이면 사진을 보낼지 먼저 묻는다(자체 동의, 설계 §5). 키가 없으면 아무것도 하지 않는다 —
/// 화면이 키 안내를 보인다.
Future<void> startTranslate(
  BuildContext context, {
  required bool camera,
}) async {
  final translator = getIt<Translator>();
  final picker = getIt<MediaPicker>();
  final l10n = AppLocalizations.of(context);

  switch (await translator.availability()) {
    case TranslateNoKey():
      return;
    case TranslateConsentNeeded(:final vendor):
      if (!context.mounted) return;
      final ok = await AppConfirmDialog.show(
        context,
        title: l10n.walkTranslateConsentTitle,
        content: l10n.walkTranslateConsentNotice(chatVendorName(l10n, vendor)),
        confirmLabel: l10n.walkTranslateConsentAccept,
        cancelLabel: l10n.walkTranslateConsentDecline,
        isDestructive: false,
        scrollable: true,
      );
      if (!ok) return;
      await translator.consent(vendor);
    case TranslateReady():
      break;
  }

  if (!context.mounted) return;
  final path = await (camera
      ? picker.pickTranslatePhoto(camera: true)
      : pickPhotoFromGallery(
          context,
          system: () => picker.pickTranslatePhoto(camera: false),
        ));
  if (path == null || !context.mounted) return;
  try {
    final rect = await TranslateCropPage.open(context, path);
    if (rect == null || !context.mounted) return;
    final id = await translator.start(path, rect);
    if (!context.mounted) return;
    if (id == null) {
      AppSnackBar.error(context, message: l10n.walkTranslateStartFailed);
      return;
    }
    await TranslationResultPage.open(context, id);
  } finally {
    // 앨범 · 카메라가 앱 캐시에 남긴 사본(위치 EXIF 포함)을 지운다 — 번역 사진은 이미 들여왔다.
    await picker.release([(path: path, kind: MediaKind.photo)]);
  }
}
