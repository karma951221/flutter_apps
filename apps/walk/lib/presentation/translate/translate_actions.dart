import 'dart:async';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';

import '../../domain/translate/translate_photo_store.dart';
import '../../domain/translate/translation.dart';
import '../../domain/translate/translation_repository.dart';
import '../../domain/translate/translator.dart';

/// 지운 뒤 사진을 지우기까지 — 이 사이 [되돌리기]면 사진을 그대로 다시 쓴다.
const translationUndoWindow = Duration(seconds: 8);

/// 번역 하나를 지우고 [되돌리기] 스낵바를 띄운다(결과 화면 ⋮ · 기록 행 길게 누르기). 받는 중이면 먼저 멈춘다.
/// 스낵바는 [messenger] 에 — 결과 화면처럼 곧 닫히는 화면은 아래 화면의 context 를 넘긴다.
Future<void> deleteTranslation(BuildContext messenger, Translation t) async {
  final l10n = AppLocalizations.of(messenger);
  final repository = getIt<TranslationRepository>();
  getIt<Translator>().cancel(t.id);
  await repository.delete(t.id);
  if (!messenger.mounted) return;
  var undone = false;
  AppSnackBar.info(
    messenger,
    message: l10n.walkTranslateDeleted,
    actionLabel: l10n.walkTranslateUndo,
    onAction: () {
      undone = true;
      unawaited(repository.restore(t));
    },
  );
  unawaited(
    Future<void>.delayed(translationUndoWindow, () async {
      if (!undone) await getIt<TranslatePhotoStore>().delete(t.id);
    }),
  );
}
