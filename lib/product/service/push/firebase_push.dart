import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:hipocapp/product/service/push/push_message.dart';
import 'package:hipocapp/product/service/push/push_permission.dart';

/// Connects Firebase Cloud Messaging to [PushPermission].
///
/// Push is optional: when Firebase cannot start (e.g. no Google Play services) the app works without it.
/// Only Android is set up; iOS needs its own GoogleService-Info.plist first.
final class FirebasePush {
  FirebasePush._();

  static const _timeout = Duration(seconds: 8);
  static bool _isReady = false;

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
      _isReady = true;
    } on Object catch (error) {
      debugPrint('[PUSH] Firebase could not start: $error');
    }
  }

  /// [onReceived]: a message came while the app is on screen; Android shows no notification then.
  /// [onOpened]: the user tapped a notification while the app was in the background.
  static void listen({required ValueChanged<PushMessage> onReceived, required ValueChanged<PushMessage> onOpened}) {
    if (!_isReady) return;
    FirebaseMessaging.onMessage.listen((message) => onReceived(PushMessage.fromRemote(message)));
    FirebaseMessaging.onMessageOpenedApp.listen((message) => onOpened(PushMessage.fromRemote(message)));
  }

  /// The notification that started the app, once; null when it was opened in another way.
  static Future<PushMessage?> takeInitialMessage() async {
    if (!_isReady) return null;
    final message = await FirebaseMessaging.instance.getInitialMessage();
    return message == null ? null : PushMessage.fromRemote(message);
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
