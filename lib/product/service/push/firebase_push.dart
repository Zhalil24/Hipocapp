import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:hipocapp/product/service/push/push_permission.dart';

/// Connects Firebase Cloud Messaging to [PushPermission].
///
/// Push is optional: when Firebase cannot start (e.g. no Google Play services) the app works without it.
/// Only Android is set up; iOS needs its own GoogleService-Info.plist first.
final class FirebasePush {
  FirebasePush._();

  static const _timeout = Duration(seconds: 8);

  static Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Firebase.initializeApp();
      PushPermission.instance
        ..tokenProvider = _token
        ..tokenRemover = _deleteToken;
      // Firebase may replace the token at any time; the API needs the new one.
      FirebaseMessaging.instance.onTokenRefresh.listen(
        (_) => unawaited(PushPermission.instance.registerDevice()),
        onError: (Object error) => debugPrint('[PUSH] token refresh failed: $error'),
      );
    } on Object catch (error) {
      debugPrint('[PUSH] Firebase could not start: $error');
    }
  }

  static Future<String?> _token() async {
    try {
      return await FirebaseMessaging.instance.getToken().timeout(_timeout);
    } on Object catch (error) {
      debugPrint('[PUSH] no token: $error');
      return null;
    }
  }

  static Future<void> _deleteToken() async {
    try {
      await FirebaseMessaging.instance.deleteToken().timeout(_timeout);
    } on Object catch (error) {
      debugPrint('[PUSH] token not deleted: $error');
    }
  }
}
