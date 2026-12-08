import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// 원문 주소를 연다. 열었으면 true. 테스트는 바꿔 끼운다.
typedef FeedLinkOpener = Future<bool> Function(Uri url);

/// 기본 [FeedLinkOpener] — 브라우저나 디시 앱(외부 앱)으로 연다.
Future<bool> openFeedLinkExternally(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

/// [url] 을 [open] 으로 열고, 못 열면 오류 스낵바를 띄운다.
Future<void> openOriginal(
  BuildContext context,
  Uri url,
  FeedLinkOpener open,
) async {
  var opened = false;
  if (url.hasScheme) {
    try {
      opened = await open(url);
    } on Object {
      opened = false;
    }
  }
  if (opened || !context.mounted) return;
  AppSnackBar.error(
    context,
    message: AppLocalizations.of(context).walkFunFeedOpenFailed,
  );
}
