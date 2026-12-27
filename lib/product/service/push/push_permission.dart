import 'package:flutter/foundation.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vexana/vexana.dart';

/// Supplies the device's push token (Firebase Cloud Messaging).
///
/// Set by `FirebasePush.initialize`. Without a provider nothing is registered and nothing is sent.
typedef PushTokenProvider = Future<String?> Function();

/// Asks for notification permission only when the user wants it, then registers the device.
final class PushPermission {
  PushPermission._();

  static final PushPermission instance = PushPermission._();

  PushTokenProvider? tokenProvider;

  /// Makes the current token invalid on this phone.
  Future<void> Function()? tokenRemover;

  Future<bool> isGranted() async => (await Permission.notification.status).isGranted;

  /// Shows the system prompt (once; afterwards the phone settings decide) and registers the device.
  Future<bool> request() async {
    final status = await Permission.notification.request();
    if (status.isGranted) {
      await registerDevice();
    }
    return status.isGranted;
  }

  /// Registers the device of a signed-in user, and asks first when the user was never asked,
  /// e.g. because the introduction was passed before notifications existed.
  /// Whoever said no is not asked again; the account settings still offer it.
  Future<void> ensureRegistered() async {
    final permission = Permission.notification;
    final wasRefused = await permission.isPermanentlyDenied || await permission.shouldShowRequestRationale;
    if (!await isGranted() && !wasRefused) {
      await request();
    } else {
      await registerDevice();
    }
  }

  /// Sends the push token to the API. Safe to call again; it only updates the device.
  /// Does nothing while signed out.
  Future<void> registerDevice() async {
    final provider = tokenProvider;
    if (provider == null || !await isGranted()) return;
    final user = await ProductStateItems.sessionManager.current();
    if (user == null || user.token.isEmpty) return;
    final token = await provider();
    if (token == null || token.isEmpty) return;
    try {
      await ProductStateItems.productNetworkManager.post<Map<String, dynamic>>(
        'api/notifications/devices',
        data: {'pushToken': token, 'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android'},
      );
    } on DioException catch (error) {
      debugPrint('[PUSH] device registration failed: ${error.message}');
    }
  }

  /// Called on logout so a shared phone stops receiving the previous user's messages.
  ///
  /// Pass [notifyServer] false when the session was rejected: the API call would only start another
  /// token refresh. Deleting the token is enough then, the server drops it on the next send.
  Future<void> unregisterDevice({bool notifyServer = true}) async {
    if (notifyServer) await _removeFromServer();
    await tokenRemover?.call();
  }

  Future<void> _removeFromServer() async {
    final provider = tokenProvider;
    if (provider == null) return;
    final token = await provider();
    if (token == null || token.isEmpty) return;
    try {
      await ProductStateItems.productNetworkManager.delete<Map<String, dynamic>>(
        'api/notifications/devices',
        queryParameters: {'token': token},
      );
    } on DioException {
      // The server also drops tokens that Firebase reports as invalid.
    }
  }
}
