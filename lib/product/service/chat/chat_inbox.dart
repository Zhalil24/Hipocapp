import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:hipocapp/product/hub/signalr_service.dart';
import 'package:hipocapp/product/service/manager/product_network_manager.dart';
import 'package:hipocapp/product/service/session/session_manager.dart';
import 'package:hipocapp/product/utility/constans/hub_constants/hub_methods.dart';
import 'package:vexana/vexana.dart';

/// Unread messages per conversation.
@immutable
final class UnreadCounts {
  const UnreadCounts({this.users = const {}, this.groups = const {}});

  final Map<int, int> users;
  final Map<int, int> groups;

  int get total => [...users.values, ...groups.values].fold(0, (sum, count) => sum + count);
}

/// Knows which messages are unread and which conversation is on screen, for the whole app.
///
/// A new message counts at once; shortly after, the server's own numbers replace the count.
final class ChatInbox {
  ChatInbox({
    required ProductNetworkManager networkManager,
    required SignalRService signalRService,
    required SessionManager sessionManager,
  })  : _networkManager = networkManager,
        _sessionManager = sessionManager {
    signalRService
      ..on(HubMethods.receivePrivateMessage, _onPrivateMessage)
      ..on(HubMethods.receiveGroupMessage, _onGroupMessage)
      // Read on another device of this user.
      ..on(HubMethods.messagesRead, (_) => _refreshSoon())
      ..statusStream.listen((status) {
        if (status == ChatConnectionStatus.connected) unawaited(refresh());
        // Signed out.
        if (status == ChatConnectionStatus.disconnected) unread.value = const UnreadCounts();
      })
      ..reconnected.listen((_) => unawaited(refresh()));
  }

  static const _refreshDelay = Duration(seconds: 1);

  final ProductNetworkManager _networkManager;
  final SessionManager _sessionManager;
  final ValueNotifier<UnreadCounts> unread = ValueNotifier(const UnreadCounts());

  Timer? _refreshTimer;
  int? _openUserId;
  int? _openGroupId;

  /// The app is on screen. In the background a message is not read, even with its chat open.
  static bool get isAppVisible {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  /// Called by the chat page for the conversation it shows.
  void openChat({int? userId, int? groupId}) {
    _openUserId = groupId == null ? userId : null;
    _openGroupId = groupId;
    _refreshSoon();
  }

  /// Does nothing when another chat was opened in the meantime.
  void closeChat({int? userId, int? groupId}) {
    if (!isOpen(userId: userId, groupId: groupId)) return;
    _openUserId = null;
    _openGroupId = null;
    _refreshSoon();
  }

  bool isOpen({int? userId, int? groupId}) =>
      groupId != null ? groupId == _openGroupId : userId != null && userId == _openUserId;

  void _onPrivateMessage(List<Object?>? args) {
    final message = args?.firstOrNull;
    final fromUserId = message is Map<String, dynamic> ? message['fromUserId'] : null;
    if (fromUserId is int) unawaited(_count(fromUserId: fromUserId));
  }

  void _onGroupMessage(List<Object?>? args) {
    final message = args?.firstOrNull;
    if (message is! Map<String, dynamic>) return;
    final fromUserId = message['fromUserId'];
    final groupId = message['groupId'];
    if (fromUserId is int && groupId is int) unawaited(_count(fromUserId: fromUserId, groupId: groupId));
  }

  Future<void> _count({required int fromUserId, int? groupId}) async {
    final me = (await _sessionManager.current())?.userId;
    final isRead = isAppVisible && isOpen(userId: fromUserId, groupId: groupId);
    if (fromUserId != me && !isRead) {
      final counts = unread.value;
      unread.value = groupId == null
          ? UnreadCounts(users: {...counts.users, fromUserId: (counts.users[fromUserId] ?? 0) + 1}, groups: counts.groups)
          : UnreadCounts(users: counts.users, groups: {...counts.groups, groupId: (counts.groups[groupId] ?? 0) + 1});
    }
    _refreshSoon();
  }

  /// Several messages in a row need only one request.
  void _refreshSoon() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(_refreshDelay, () => unawaited(refresh()));
  }

  Future<void> refresh() async {
    final user = await _sessionManager.current();
    if (user == null || user.token.isEmpty) return;
    try {
      final response = await _networkManager.get<Map<String, dynamic>>('api/chat/unread-summary');
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) return;
      unread.value = UnreadCounts(users: _counts(data['private'], 'fromUserId'), groups: _counts(data['groups'], 'groupId'));
    } on DioException {
      // Offline: keep the last numbers, the next connection refreshes them.
    }
  }

  static Map<int, int> _counts(Object? rows, String key) => {
        if (rows is List<dynamic>)
          for (final row in rows)
            if (row is Map<String, dynamic> && row[key] is int && row['count'] is int) row[key] as int: row['count'] as int,
      };
}
