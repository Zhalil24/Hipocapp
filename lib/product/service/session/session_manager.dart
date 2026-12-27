import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:hipocapp/product/cache/model/user_cache_model.dart';
import 'package:hipocapp/product/init/config/app_environment.dart';
import 'package:hipocapp/product/utility/enums/app_permission.dart';
import 'package:vexana/vexana.dart';

/// Keeps the access token fresh.
///
/// The API gives a short-lived access token and a refresh token. The refresh token rotates:
/// every refresh returns a new pair and the old refresh token stops working, so only one
/// refresh may run at a time; concurrent callers wait for the same one.
final class SessionManager {
  SessionManager({required SharedCacheOperation<UserCacheModel> userCache}) : _userCache = userCache;

  static const _cacheKey = 'user_token';
  static const _refreshMargin = Duration(seconds: 60);

  final SharedCacheOperation<UserCacheModel> _userCache;
  final Dio _dio = Dio(BaseOptions(baseUrl: AppEnvironmentItems.baseUrl.value, validateStatus: (status) => status != null && status < 500));
  Completer<bool>? _refreshing;

  /// Called when the session cannot be renewed (e.g. to go to the login page).
  VoidCallback? onSessionExpired;

  Future<UserCacheModel?> current() => _userCache.get(_cacheKey);

  /// Stores the login answer (the "data" object of /Login, /Refresh or /GoogleLogin).
  Future<void> saveFromLogin(Map<String, dynamic> user) async {
    final accessToken = user['accessToken'] as Map<String, dynamic>? ?? const {};
    final expiration = accessToken['expiration'] as String?;
    await _userCache.add(
      UserCacheModel(
        token: (accessToken['token'] as String?) ?? '',
        userId: (user['id'] as int?) ?? 0,
        userName: (user['username'] as String?) ?? '',
        refreshToken: (accessToken['reToken'] as String?) ?? '',
        tokenExpiration: expiration == null ? null : _parseUtc(expiration),
      ),
    );
  }

  /// A valid access token, refreshed first when it expires within a minute. Empty when signed out.
  Future<String> freshAccessToken() async {
    final user = await current();
    if (user == null || user.token.isEmpty) return '';
    final expiresAt = user.tokenExpiration;
    final expiresSoon = expiresAt != null && expiresAt.difference(DateTime.now().toUtc()) < _refreshMargin;
    if (expiresSoon && user.refreshToken.isNotEmpty) {
      await refresh();
      return (await current())?.token ?? '';
    }
    return user.token;
  }

  /// Gets a new token pair. Returns false when the user has to sign in again.
  Future<bool> refresh() {
    final running = _refreshing;
    if (running != null) return running.future;

    final completer = Completer<bool>();
    _refreshing = completer;
    _doRefresh().then(completer.complete, onError: (Object _) => completer.complete(false)).whenComplete(() => _refreshing = null);
    return completer.future;
  }

  Future<bool> _doRefresh() async {
    final user = await current();
    final refreshToken = user?.refreshToken ?? '';
    if (refreshToken.isEmpty) return false;
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'api/user/Refresh',
        data: {'refreshToken': refreshToken, 'deviceName': defaultTargetPlatform.name},
      );
      final body = response.data;
      if (body?['isSuccess'] == true && body?['data'] is Map<String, dynamic>) {
        await saveFromLogin(body!['data'] as Map<String, dynamic>);
        return true;
      }
    } on DioException {
      // No network: keep the session and try again on the next request.
      return false;
    }
    onSessionExpired?.call();
    return false;
  }

  /// The user's permissions, see [AppPermission]. Empty for guests and normal users.
  final ValueNotifier<Set<String>> permissions = ValueNotifier(const {});

  /// Only hides what the user cannot do; the API checks every request anyway.
  bool hasPermission(AppPermission permission) => permissions.value.contains(permission.value);

  Future<void> loadPermissions() async {
    final token = await freshAccessToken();
    if (token.isEmpty) return;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'api/user/me/permissions',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      permissions.value = ((response.data?['data'] as List<dynamic>?) ?? const []).map((e) => e.toString()).toSet();
    } on DioException {
      // Keep the previous list when offline.
    }
  }

  /// Ends this device's session on the server and forgets it here.
  Future<void> logout() async {
    final refreshToken = (await current())?.refreshToken ?? '';
    permissions.value = const {};
    await _userCache.remove(_cacheKey);
    if (refreshToken.isEmpty) return;
    try {
      await _dio.post<void>('api/user/Logout', data: {'refreshToken': refreshToken});
    } on DioException {
      // Signing out locally is enough when the server cannot be reached.
    }
  }

  /// The API sends UTC times without a zone suffix.
  static DateTime? _parseUtc(String value) {
    final hasZone = value.endsWith('Z') || RegExp(r'[+-]\d\d:\d\d$').hasMatch(value);
    return DateTime.tryParse(hasZone ? value : '${value}Z')?.toUtc();
  }
}
