import 'dart:async';
import 'dart:math';

import 'package:core/core.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/chat/view_model/state/chat_view_state.dart';
import 'package:hipocapp/product/cache/model/user_cache_model.dart';
import 'package:hipocapp/product/hub/signalr_service.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/service/chat/chat_inbox.dart';
import 'package:hipocapp/product/service/interface/message_operation.dart';
import 'package:hipocapp/product/state/base/base_cuibt.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/utility/chat/message_pages.dart';
import 'package:hipocapp/product/utility/constans/hub_constants/hub_methods.dart';
import 'package:hipocapp/product/utility/date/chat_time.dart';
import 'package:signalr_netcore/hub_connection.dart';

/// One open conversation (private or group).
///
/// Sends are optimistic: the message shows at once with a client id and is replaced by the
/// server's copy when confirmed. A failed send can be retried with the same id; the server
/// never stores it twice. After a reconnect the conversation is reloaded, so nothing is missed.
final class ChatViewModel extends BaseCubit<ChatViewState> {
  ChatViewModel({
    required MessageOperation messageOperation,
    required SharedCacheOperation<UserCacheModel> userCacheOperation,
    required HubConnection hubConnection,
    required this.toUserId,
    required bool manageSignalRLifecycle,
  })  : _messageOperation = messageOperation,
        _hubConnection = hubConnection,
        _userCacheOperation = userCacheOperation,
        super(
          const ChatViewState(
            isLoading: false,
          ),
        );

  static const _typingVisible = Duration(seconds: 4);
  static const _typingThrottle = Duration(seconds: 3);

  final int toUserId;
  late final MessageOperation _messageOperation;
  late final SharedCacheOperation<UserCacheModel> _userCacheOperation;
  late final HubConnection _hubConnection;
  bool _isListening = false;
  bool _isLoadingOlder = false;
  int? _activeGroupId;
  int _peerUserId = 0;
  DateTime _lastTypingSent = DateTime.fromMillisecondsSinceEpoch(0);
  StreamSubscription<void>? _reconnectSubscription;
  final Map<String, MethodInvocationFunc> _handlers = {};

  SignalRService get _signalR => ProductStateItems.signalRService;

  static Object? _first(List<Object?>? args) => args == null || args.isEmpty ? null : args.first;

  bool get isConnected => _hubConnection.state == HubConnectionState.Connected;

  void _setLoading(bool value) {
    emit(state.copyWith(isLoading: value));
  }

  void clearServiceMessage() {
    emit(state.copyWith(serviceResponseMessage: null));
  }

  void setServiceRespnonse(String? message) {
    emit(state.copyWith(serviceResponseMessage: message));
  }

  Future<void> initialize({
    int? groupId,
    int? toUserId,
  }) async {
    _setLoading(true);
    try {
      await _getUserId();
      // Left again already.
      if (isClosed) return;
      _activeGroupId = groupId;
      _peerUserId = toUserId ?? this.toUserId;
      ProductStateItems.chatInbox.openChat(userId: _peerUserId, groupId: groupId);
      startListeningMessages();
      try {
        await _signalR.startConnection();
      } on Object catch (error) {
        // History still loads over HTTP; the service keeps retrying the connection.
        debugPrint('[CHAT] connection not ready: $error');
      }
      _reconnectSubscription ??= _signalR.reconnected.listen((_) => unawaited(_reload()));
      await _reload();
    } finally {
      _setLoading(false);
    }
  }

  /// Loads the end of the conversation, at the start and after a reconnect.
  Future<void> _reload() async {
    await _loadPage();
    _markRead();
  }

  /// The user tapped "try again" after the messages could not be loaded.
  Future<void> retryLoad() async {
    _setLoading(true);
    await _reload();
    _setLoading(false);
  }

  /// Loads the messages before the first one on screen.
  Future<void> loadOlder() async {
    if (_isLoadingOlder || !state.hasOlder) return;
    _isLoadingOlder = true;
    try {
      await _loadPage(isNewest: false);
    } finally {
      _isLoadingOlder = false;
    }
  }

  Future<void> _loadPage({bool isNewest = true}) async {
    final groupId = _activeGroupId;
    if (groupId != null) {
      final beforeId = isNewest ? null : state.groupMessageList?.map((m) => m.id).nonNulls.firstOrNull;
      final page = await _messageOperation.getGroupMessages(groupId, beforeId: beforeId);
      if (page == null) return emit(state.copyWith(isLoadFailed: true));
      final merged = mergeMessages(
        current: state.groupMessageList ?? const <GroupMessageModel>[],
        page: page,
        idOf: (m) => m.id,
        clientIdOf: (m) => m.clientMessageId,
        pageSize: MessageOperation.pageSize,
        isNewest: isNewest,
      );
      emit(state.copyWith(groupMessageList: merged, hasOlder: _hasOlder(page.length, isNewest, page.firstOrNull?.id, merged.firstOrNull?.id), isLoadFailed: false));
    } else if (_peerUserId != 0) {
      final beforeId = isNewest ? null : state.messageList?.map((m) => m.id).nonNulls.firstOrNull;
      final page = await _messageOperation.getConversation(_peerUserId, beforeId: beforeId);
      if (page == null) return emit(state.copyWith(isLoadFailed: true));
      final merged = mergeMessages(
        current: state.messageList ?? const <MessageListModel>[],
        page: page,
        idOf: (m) => m.id,
        clientIdOf: (m) => m.clientMessageId,
        pageSize: MessageOperation.pageSize,
        isNewest: isNewest,
      );
      emit(state.copyWith(messageList: merged, hasOlder: _hasOlder(page.length, isNewest, page.firstOrNull?.id, merged.firstOrNull?.id), isLoadFailed: false));
    }
  }

  /// A full page means there may be more before it, unless older messages are on screen already.
  bool _hasOlder(int pageLength, bool isNewest, int? firstOfPage, int? firstOnScreen) =>
      isNewest && firstOfPage != firstOnScreen ? state.hasOlder : pageLength >= MessageOperation.pageSize;

  /// Tells the server that the open conversation was read; not while the app is in the background.
  void _markRead() {
    if (!ChatInbox.isAppVisible) return;
    final groupId = _activeGroupId;
    if (groupId != null) {
      _signalR.signal(HubMethods.markGroupRead, [groupId]);
    } else if (_peerUserId != 0) {
      _signalR.signal(HubMethods.markRead, [_peerUserId]);
    }
  }

  Future<int> _getUserId() async {
    final cachedUser = await _userCacheOperation.get('user_token');
    final userId = cachedUser!.userId;
    final userName = cachedUser.userName;
    emit(state.copyWith(currentUserId: userId, userName: userName));
    return userId;
  }

  Future<void> sendPrivateMessage({
    required int toUserId,
    required String messageText,
  }) =>
      _sendPrivate(toUserId: toUserId, messageText: messageText, clientMessageId: _newClientId());

  /// Sends a failed message again with the same client id.
  Future<void> retryPrivateMessage(MessageListModel message) => _sendPrivate(
        toUserId: message.toUserId ?? _peerUserId,
        messageText: message.messageText ?? '',
        clientMessageId: message.clientMessageId ?? _newClientId(),
      );

  Future<void> _sendPrivate({
    required int toUserId,
    required String messageText,
    required String clientMessageId,
  }) async {
    final me = await _getUserId();
    _upsertPrivate(
      MessageListModel(
        fromUserId: me,
        toUserId: toUserId,
        messageText: messageText,
        sentAt: ChatTime.now(),
        isRead: false,
        clientMessageId: clientMessageId,
        isPending: true,
      ),
    );
    try {
      final saved = await _signalR.invoke(HubMethods.sendPrivate, [toUserId, messageText, clientMessageId]);
      if (saved is Map<String, dynamic>) {
        _upsertPrivate(MessageListModel.fromJson(saved).copyWith(clientMessageId: clientMessageId, isPending: false, isFailed: false));
      }
    } on Object catch (error) {
      _markPrivateFailed(clientMessageId);
      setServiceRespnonse(
        error.toString().contains('blocked') ? LocaleKeys.chat_peer_blocked.tr() : LocaleKeys.chat_send_failed.tr(),
      );
    }
  }

  void _upsertPrivate(MessageListModel message) {
    final list = List<MessageListModel>.from(state.messageList ?? []);
    final index = list.indexWhere(
      (m) => (message.id != null && message.id != 0 && m.id == message.id) || (message.clientMessageId != null && m.clientMessageId == message.clientMessageId),
    );
    if (index >= 0) {
      list[index] = message;
    } else {
      list.add(message);
    }
    emit(state.copyWith(messageList: list));
  }

  void _markPrivateFailed(String clientMessageId) {
    final list = (state.messageList ?? [])
        .map((m) => m.clientMessageId == clientMessageId ? m.copyWith(isPending: false, isFailed: true) : m)
        .toList();
    emit(state.copyWith(messageList: list));
  }

  /// Throttled "typing…" signal for the other side.
  void onTyping() {
    final now = DateTime.now();
    if (now.difference(_lastTypingSent) < _typingThrottle) return;
    _lastTypingSent = now;
    final groupId = _activeGroupId;
    if (groupId != null) {
      _signalR.signal(HubMethods.typingInGroup, [groupId]);
    } else if (_peerUserId != 0) {
      _signalR.signal(HubMethods.typing, [_peerUserId]);
    }
  }

  Timer? _typingTimer;

  /// Shows "typing…" and hides it again unless another signal arrives.
  void _showTyping() {
    emit(state.copyWith(typingUntil: DateTime.now().add(_typingVisible)));
    _typingTimer?.cancel();
    _typingTimer = Timer(_typingVisible, () {
      if (!isClosed) emit(state.copyWith(typingUntil: null));
    });
  }

  void startListeningMessages() {
    if (_isListening) {
      return;
    }
    _isListening = true;

    _handlers[HubMethods.receivePrivateMessage] = (List<Object?>? args) {
      final data = _first(args);
      if (data is! Map<String, dynamic>) return;
      final message = MessageListModel.fromJson(data);
      final me = state.currentUserId;
      final fromPeer = message.fromUserId == _peerUserId && message.toUserId == me;
      final fromMyOtherDevice = message.fromUserId == me && message.toUserId == _peerUserId;
      if (!fromPeer && !fromMyOtherDevice) return;
      _upsertPrivate(message);
      if (fromPeer) {
        emit(state.copyWith(typingUntil: null));
        // The conversation is open, so the message is read now (read receipt for the sender).
        _markRead();
      }
    };

    _handlers[HubMethods.receiveGroupMessage] = (List<Object?>? args) {
      final data = _first(args);
      if (data is! Map<String, dynamic> || data['groupId'] != _activeGroupId) return;
      _upsertGroup(GroupMessageModel.fromJson(data));
      _markRead();
    };

    _handlers[HubMethods.messagesRead] = (List<Object?>? args) {
      if (_first(args) != _peerUserId) return;
      final list = (state.messageList ?? []).map((m) => m.toUserId == _peerUserId ? m.copyWith(isRead: true) : m).toList();
      emit(state.copyWith(messageList: list));
    };

    _handlers[HubMethods.userTyping] = (List<Object?>? args) {
      if (_activeGroupId == null && _first(args) == _peerUserId) {
        _showTyping();
      }
    };

    _handlers[HubMethods.groupTyping] = (List<Object?>? args) {
      if (args != null && args.isNotEmpty && args.first == _activeGroupId) {
        _showTyping();
      }
    };

    void closeGroup(List<Object?>? args) {
      if (_first(args) == _activeGroupId) {
        emit(state.copyWith(isGroupClosed: true, serviceResponseMessage: LocaleKeys.chat_no_group_access.tr()));
      }
    }

    _handlers[HubMethods.removedFromGroup] = closeGroup;
    _handlers[HubMethods.groupDeleted] = closeGroup;

    _handlers.forEach(_hubConnection.on);
  }

  Future<void> sendMessageGroup({
    required String message,
    required int groupId,
  }) =>
      _sendGroup(groupId: groupId, messageText: message, clientMessageId: _newClientId());

  Future<void> retryGroupMessage(GroupMessageModel message) => _sendGroup(
        groupId: message.groupId ?? _activeGroupId ?? 0,
        messageText: message.messageText ?? '',
        clientMessageId: message.clientMessageId ?? _newClientId(),
      );

  Future<void> _sendGroup({
    required int groupId,
    required String messageText,
    required String clientMessageId,
  }) async {
    final me = await _getUserId();
    _upsertGroup(
      GroupMessageModel(
        groupId: groupId,
        fromUserId: me,
        fromUserName: state.userName,
        messageText: messageText,
        sentOn: ChatTime.now(),
        clientMessageId: clientMessageId,
        isPending: true,
      ),
    );
    try {
      final saved = await _signalR.invoke(HubMethods.sendGroup, [groupId, messageText, clientMessageId]);
      if (saved is Map<String, dynamic>) {
        _upsertGroup(GroupMessageModel.fromJson(saved).copyWith(clientMessageId: clientMessageId, isPending: false, isFailed: false));
      }
    } on Object {
      final list = (state.groupMessageList ?? [])
          .map((m) => m.clientMessageId == clientMessageId ? m.copyWith(isPending: false, isFailed: true) : m)
          .toList();
      emit(state.copyWith(groupMessageList: list));
      setServiceRespnonse(LocaleKeys.chat_send_failed.tr());
    }
  }

  void _upsertGroup(GroupMessageModel message) {
    final list = List<GroupMessageModel>.from(state.groupMessageList ?? []);
    final index = list.indexWhere(
      (m) => (message.id != null && message.id != 0 && m.id == message.id) || (message.clientMessageId != null && m.clientMessageId == message.clientMessageId),
    );
    if (index >= 0) {
      list[index] = message;
    } else {
      list.add(message);
    }
    emit(state.copyWith(groupMessageList: list));
  }

  /// Stops listening; the connection stays open app-wide (closed on logout).
  Future<void> disposeLifecycle({
    int? groupId,
  }) async {
    try {
      ProductStateItems.chatInbox.closeChat(userId: _peerUserId, groupId: _activeGroupId);
      _typingTimer?.cancel();
      _handlers.forEach((method, handler) => _hubConnection.off(method, method: handler));
      _handlers.clear();
      _isListening = false;
      await _reconnectSubscription?.cancel();
      _reconnectSubscription = null;
    } on Object catch (error, stackTrace) {
      debugPrint('[CHAT][SIGNALR][DISPOSE] $error');
      debugPrint('[CHAT][SIGNALR][STACK] $stackTrace');
    }
  }

  static final _random = Random.secure();

  /// A random version-4 UUID.
  static String _newClientId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
