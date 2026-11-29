import 'dart:async';
import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/chat/view_model/state/chat_view_state.dart';
import 'package:hipocapp/product/cache/model/user_cache_model.dart';
import 'package:hipocapp/product/hub/signalr_service.dart';
import 'package:hipocapp/product/service/interface/message_operation.dart';
import 'package:hipocapp/product/state/base/base_cuibt.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/utility/constans/hub_constants/hub_methods.dart';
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
      _activeGroupId = groupId;
      _peerUserId = toUserId ?? this.toUserId;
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

  /// Loads the open conversation again, keeping messages that are still being sent.
  Future<void> _reload() async {
    final groupId = _activeGroupId;
    if (groupId != null) {
      await getGroupMessage(groupId);
      _signalR.signal(HubMethods.markGroupRead, [groupId]);
    } else if (_peerUserId != 0) {
      await getMessageList(_peerUserId);
      await markMessage(_peerUserId);
    }
  }

  Future<int> _getUserId() async {
    final cachedUser = await _userCacheOperation.get('user_token');
    final userId = cachedUser!.userId;
    final userName = cachedUser.userName;
    emit(state.copyWith(currentUserId: userId, userName: userName));
    return userId;
  }

  Future<void> getMessageList(int toUserId) async {
    final fromUserId = await _getUserId();
    final response = await _messageOperation.getMessageList(fromUserId, toUserId);
    final loaded = response.map((message) => _withVisiblePrivateMessageTime(message, currentUserId: fromUserId)).toList();
    final unsent = (state.messageList ?? []).where(
      (m) => (m.isPending || m.isFailed) && !loaded.any((l) => l.clientMessageId != null && l.clientMessageId == m.clientMessageId),
    );
    emit(state.copyWith(messageList: [...loaded, ...unsent]));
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
        sentAt: DateTime.now().toIso8601String(),
        isRead: false,
        clientMessageId: clientMessageId,
        isPending: true,
      ),
    );
    try {
      final saved = await _signalR.invoke(HubMethods.sendPrivate, [toUserId, messageText, clientMessageId]);
      if (saved is Map<String, dynamic>) {
        _upsertPrivate(MessageListModel.fromCamelCase(saved).copyWith(clientMessageId: clientMessageId, isPending: false, isFailed: false));
      }
    } on Object catch (error) {
      _markPrivateFailed(clientMessageId);
      setServiceRespnonse(
        error.toString().contains('blocked') ? 'Bu kullanıcıyla mesajlaşamazsınız.' : 'Mesaj gönderilemedi. Bağlantı gelince tekrar deneyin.',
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
      final message = MessageListModel.fromCamelCase(data);
      final me = state.currentUserId;
      final fromPeer = message.fromUserId == _peerUserId && message.toUserId == me;
      final fromMyOtherDevice = message.fromUserId == me && message.toUserId == _peerUserId;
      if (!fromPeer && !fromMyOtherDevice) return;
      _upsertPrivate(message);
      if (fromPeer) {
        emit(state.copyWith(typingUntil: null));
        // The conversation is open, so the message is read now (read receipt for the sender).
        _signalR.signal(HubMethods.markRead, [_peerUserId]);
      }
    };

    _handlers[HubMethods.receiveGroupMessage] = (List<Object?>? args) {
      final data = _first(args);
      if (data is! Map<String, dynamic> || data['groupId'] != _activeGroupId) return;
      _upsertGroup(GroupMessageModel.fromJson(data));
      _signalR.signal(HubMethods.markGroupRead, [_activeGroupId!]);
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
        emit(state.copyWith(isGroupClosed: true, serviceResponseMessage: 'Bu gruba artık erişiminiz yok.'));
      }
    }

    _handlers[HubMethods.removedFromGroup] = closeGroup;
    _handlers[HubMethods.groupDeleted] = closeGroup;

    _handlers.forEach(_hubConnection.on);
  }

  Future<void> markMessage(int toUserId) async {
    final model = MarkMessageModel(
      fromUserId: toUserId,
      toUserId: await _getUserId(),
    );
    await _messageOperation.markMessage(model);
  }

  Future<void> getGroupMessage(int groupId) async {
    await _getUserId();
    final loaded = await _messageOperation.getGroupMessage(groupId) ?? <GroupMessageModel>[];
    final unsent = (state.groupMessageList ?? []).where(
      (m) => (m.isPending || m.isFailed) && !loaded.any((l) => l.clientMessageId != null && l.clientMessageId == m.clientMessageId),
    );
    emit(state.copyWith(groupMessageList: [...loaded, ...unsent]));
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
        sentOn: DateTime.now().toIso8601String(),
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
      setServiceRespnonse('Mesaj gönderilemedi. Bağlantı gelince tekrar deneyin.');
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
      _typingTimer?.cancel();
      await _reconnectSubscription?.cancel();
      _reconnectSubscription = null;
      _handlers.forEach((method, handler) => _hubConnection.off(method, method: handler));
      _handlers.clear();
      _isListening = false;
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

  MessageListModel _withVisiblePrivateMessageTime(
    MessageListModel message, {
    required int currentUserId,
  }) {
    if (message.fromUserId == currentUserId) {
      return message;
    }

    return message.copyWith(
      sentAt: DateTime.now().toIso8601String(),
    );
  }
}
