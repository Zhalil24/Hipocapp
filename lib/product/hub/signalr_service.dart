import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hipocapp/product/init/config/app_environment.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/utility/constans/hub_constants/hub_methods.dart';
import 'package:signalr_netcore/hub_connection.dart';
import 'package:signalr_netcore/hub_connection_builder.dart';
import 'package:signalr_netcore/iretry_policy.dart';
import 'package:signalr_netcore/signalr_client.dart';

/// Connection states shown in the UI (a small banner while reconnecting).
enum ChatConnectionStatus { disconnected, connecting, connected, reconnecting }

/// Waits 0, 2, 5, 10 seconds, then every 30 seconds — and never gives up.
final class _ForeverRetryPolicy implements IRetryPolicy {
  static const _delays = [0, 2000, 5000, 10000];

  @override
  int? nextRetryDelayInMilliseconds(RetryContext retryContext) {
    final attempt = retryContext.previousRetryCount;
    return attempt < _delays.length ? _delays[attempt] : 30000;
  }
}

/// One SignalR connection for the whole app.
///
/// The server adds every connection to the user's groups itself, so a reconnect cannot miss
/// group messages. After a reconnect, listeners of [reconnected] fetch what they missed
/// from the API (/api/chat/sync).
final class SignalRService {
  SignalRService() {
    _hubConnection = HubConnectionBuilder()
        .withUrl(
          AppEnvironmentItems.baseUrl.value + HubMethods.hub,
          options: HttpConnectionOptions(
            transport: HttpTransportType.WebSockets,
            // Refreshed first when it is about to expire.
            accessTokenFactory: () => ProductStateItems.sessionManager.freshAccessToken(),
          ),
        )
        .withAutomaticReconnect(reconnectPolicy: _ForeverRetryPolicy())
        .build();

    _hubConnection
      ..onreconnecting(({error}) => _setStatus(ChatConnectionStatus.reconnecting))
      ..onreconnected(({connectionId}) {
        _setStatus(ChatConnectionStatus.connected);
        _reconnected.add(null);
      })
      // The server closed the connection: start over unless we stopped on purpose.
      ..onclose(({error}) {
        if (_stopped) {
          _setStatus(ChatConnectionStatus.disconnected);
          return;
        }
        _setStatus(ChatConnectionStatus.reconnecting);
        _scheduleRestart(0);
      });
  }

  late final HubConnection _hubConnection;
  final _status = StreamController<ChatConnectionStatus>.broadcast();
  final _reconnected = StreamController<void>.broadcast();
  ChatConnectionStatus _currentStatus = ChatConnectionStatus.disconnected;
  Future<void>? _starting;
  Timer? _retryTimer;
  bool _stopped = true;

  HubConnection get connection => _hubConnection;

  ChatConnectionStatus get status => _currentStatus;

  Stream<ChatConnectionStatus> get statusStream => _status.stream;

  /// Fires after the connection came back, so screens can fetch what they missed.
  Stream<void> get reconnected => _reconnected.stream;

  bool get isConnected => _hubConnection.state == HubConnectionState.Connected;

  void _setStatus(ChatConnectionStatus value) {
    _currentStatus = value;
    _status.add(value);
  }

  void _scheduleRestart(int attempt) {
    _retryTimer?.cancel();
    const delays = [0, 2000, 5000, 10000];
    final delay = Duration(milliseconds: attempt < delays.length ? delays[attempt] : 30000);
    _retryTimer = Timer(delay, () async {
      if (_stopped) return;
      try {
        await _connect();
        _reconnected.add(null);
      } on Object catch (error) {
        debugPrint('[SIGNALR] restart failed: $error');
        _scheduleRestart(attempt + 1);
      }
    });
  }

  Future<void> _connect() async {
    if (_hubConnection.state == HubConnectionState.Disconnected) {
      if (_currentStatus != ChatConnectionStatus.reconnecting) _setStatus(ChatConnectionStatus.connecting);
      await _hubConnection.start();
    }
    _setStatus(ChatConnectionStatus.connected);
  }

  /// Safe to call many times: every caller waits for the same start.
  Future<void> startConnection() {
    _stopped = false;
    if (isConnected) return Future.value();
    return _starting ??= _connect().catchError((Object error) {
      debugPrint('[SIGNALR] start failed, retrying: $error');
      _setStatus(ChatConnectionStatus.reconnecting);
      _scheduleRestart(1);
    }).whenComplete(() => _starting = null);
  }

  /// Called when the app returns to the foreground: reconnect if needed and resync.
  Future<void> onAppResumed() async {
    if (_stopped) return;
    if (!isConnected) {
      await startConnection();
    }
    _reconnected.add(null);
  }

  Future<void> joinGroup(int groupId) async {
    await startConnection();
    await _hubConnection.invoke(HubMethods.joinGroup, args: [groupId]);
  }

  Future<void> leaveGroup(int groupId) async {
    if (isConnected) {
      await _hubConnection.invoke(HubMethods.leaveGroup, args: [groupId]);
    }
  }

  void on(String methodName, void Function(List<Object?>? args) callback) {
    _hubConnection.on(methodName, callback);
  }

  void off(String methodName, void Function(List<Object?>? args) callback) {
    _hubConnection.off(methodName, method: callback);
  }

  /// Calls a hub method and waits for its answer; throws when offline or on a server error.
  Future<Object?> invoke(String method, List<Object> args) async {
    await startConnection();
    return _hubConnection.invoke(method, args: args);
  }

  Future<void> send(String method, List<Object> args) async {
    await invoke(method, args);
  }

  /// Fire-and-forget signals such as "typing"; dropped while offline.
  void signal(String method, List<Object> args) {
    if (!isConnected) return;
    unawaited(_hubConnection.send(method, args: args).catchError((Object _) {}));
  }

  Future<void> stop() async {
    _stopped = true;
    _retryTimer?.cancel();
    await _hubConnection.stop();
    _setStatus(ChatConnectionStatus.disconnected);
  }
}
