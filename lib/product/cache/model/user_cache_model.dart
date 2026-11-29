import 'package:core/core.dart';
import 'package:kartal/kartal.dart';

/// The signed-in user's session. Older app versions stored only token, userId and userName;
/// refreshToken and tokenExpiration are optional so those caches still load.
final class UserCacheModel with CacheModel {
  UserCacheModel({
    required this.token,
    required this.userId,
    required this.userName,
    this.refreshToken = '',
    this.tokenExpiration,
  });

  UserCacheModel.empty()
      : token = '',
        userId = 0,
        userName = '',
        refreshToken = '',
        tokenExpiration = null;

  final String token;
  final int userId;
  final String userName;

  /// Exchanged for a new token pair at /api/user/Refresh; rotates on every use.
  final String refreshToken;

  /// UTC time the access token expires.
  final DateTime? tokenExpiration;

  @override
  UserCacheModel fromDynamicJson(dynamic json) {
    final jsonMap = json as Map<String, dynamic>?;
    if (jsonMap == null || !jsonMap.containsKey('token') || !jsonMap.containsKey('userId') || !jsonMap.containsKey('userName')) {
      CustomLogger.showError<UserCacheModel>(
        'Json cannot be null or missing token, userId, or userName field',
      );
      return this;
    }
    final expiration = jsonMap['tokenExpiration'] as String?;
    return UserCacheModel(
      token: jsonMap['token'] as String,
      userId: jsonMap['userId'] as int,
      userName: jsonMap['userName'] as String,
      refreshToken: (jsonMap['refreshToken'] as String?) ?? '',
      tokenExpiration: expiration == null ? null : DateTime.tryParse(expiration),
    );
  }

  @override
  String get id => 'user_token';

  @override
  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'userId': userId,
      'userName': userName,
      'refreshToken': refreshToken,
      'tokenExpiration': tokenExpiration?.toIso8601String(),
    };
  }

  UserCacheModel copyWith({
    String? token,
    int? userId,
    String? userName,
    String? refreshToken,
    DateTime? tokenExpiration,
  }) {
    return UserCacheModel(
      token: token ?? this.token,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      refreshToken: refreshToken ?? this.refreshToken,
      tokenExpiration: tokenExpiration ?? this.tokenExpiration,
    );
  }
}
