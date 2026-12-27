import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';

/// Tells the user about a new version and opens the Google Play page.
///
/// Google Play answers whether this device can update, so nothing has to be changed for a release.
/// It only answers for an app that was installed from Google Play; otherwise nothing is shown.
final class AppUpdateChecker {
  const AppUpdateChecker._();

  static final _storePage = Uri.parse('https://play.google.com/store/apps/details?id=com.hipocapp.hipocappv1');

  /// Asked once each time the app starts.
  static bool _isShown = false;

  static Future<void> check(BuildContext context) async {
    if (_isShown || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) return;
    } on PlatformException {
      // Not installed from Google Play, or offline.
      return;
    }
    if (_isShown || !context.mounted) return;

    _isShown = true;
    final openStore = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.system_update_rounded),
        title: Text(LocaleKeys.app_update_title.tr()),
        content: Text(LocaleKeys.app_update_message.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(LocaleKeys.app_update_later.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(LocaleKeys.app_update_action.tr()),
          ),
        ],
      ),
    );
    if (openStore ?? false) await launchUrl(_storePage, mode: LaunchMode.externalApplication);
  }
}
