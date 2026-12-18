import 'dart:async';
import 'dart:developer';

import 'package:rafiq/core/constants/api_constants.dart';
import 'package:rafiq/core/storage/token_storage.dart';
import 'package:signalr_netcore/signalr_client.dart';

/// The SignalR connection to the chat hub. There is ONE instance for the
/// whole app. Everything that arrives is published on broadcast streams, so
/// any number of Cubits can listen without overwriting each other.
class ChatRealtimeDataSource {
  ChatRealtimeDataSource(this._tokenStorage);

  final TokenStorage _tokenStorage;

  HubConnection? _hub;
  Future<void>? _connecting;

  final _messages = StreamController<Map<String, dynamic>>.broadcast();
  final _presence =
      StreamController<({String userId, bool isOnline})>.broadcast();
  final _typing = StreamController<({String userId, bool isTyping})>.broadcast();

  Stream<Map<String, dynamic>> get messages => _messages.stream;
  Stream<({String userId, bool isOnline})> get presence => _presence.stream;
  Stream<({String userId, bool isTyping})> get typing => _typing.stream;

  bool get isConnected => _hub?.state == HubConnectionState.Connected;

  /// Opens the connection. Does nothing if it is open or opening.
  Future<void> connect() {
    if (isConnected) return Future.value();
    return _connecting ??= _open().whenComplete(() => _connecting = null);
  }

  Future<void> _open() async {
    final hub = HubConnectionBuilder()
        .withUrl(
          ApiConstants.chatHubUrl,
          options: HttpConnectionOptions(
            // Read on every (re)connect, so a refreshed token is used.
            accessTokenFactory: () async => _tokenStorage.accessToken ?? '',
            transport: HttpTransportType.WebSockets,
            requestTimeout: 15000,
          ),
        )
        .withAutomaticReconnect()
        .build();
    hub.serverTimeoutInMilliseconds = 30000;

    hub.on('ReceiveMessage', (args) {
      final payload = _firstMap(args);
      if (payload != null) _messages.add(payload);
    });
    hub.on('UserOnline', (args) => _onPresence(args, true));
    hub.on('UserOffline', (args) => _onPresence(args, false));
    hub.on('UserTyping', (args) {
      final payload = _firstMap(args);
      if (payload == null) return;
      final userId =
          payload['senderId']?.toString() ??
          payload['SenderId']?.toString() ??
          '';
      final isTyping = payload['isTyping'] ?? payload['IsTyping'] ?? false;
      _typing.add((userId: userId, isTyping: isTyping == true));
    });

    await hub.start();
    _hub = hub;
    log('SignalR connected', name: 'ChatRealtime');
  }

  Future<void> disconnect() async {
    final hub = _hub;
    _hub = null;
    try {
      await hub?.stop();
    } catch (e) {
      // Already closed or never connected: nothing to clean up.
      log('SignalR stop failed: $e', name: 'ChatRealtime');
    }
  }

  /// Throws if the connection is not open.
  Future<void> send(String method, List<Object> args) async {
    final hub = _hub;
    if (hub == null || hub.state != HubConnectionState.Connected) {
      throw StateError('Chat connection is not open');
    }
    await hub.send(method, args: args);
  }

  void _onPresence(List<Object?>? args, bool isOnline) {
    final payload = _firstMap(args);
    if (payload == null) return;
    final userId =
        payload['userId']?.toString() ?? payload['UserId']?.toString() ?? '';
    _presence.add((userId: userId, isOnline: isOnline));
  }

  Map<String, dynamic>? _firstMap(List<Object?>? args) {
    if (args == null || args.isEmpty) return null;
    final first = args.first;
    return first is Map ? Map<String, dynamic>.from(first) : null;
  }
}
