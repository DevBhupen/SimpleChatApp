import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/app_config.dart';

class WsClient {
  final String url;
  WebSocketChannel? _channel;
  final _incoming = StreamController<Map<String, dynamic>>.broadcast();
  final _status = StreamController<WsStatus>.broadcast();
  final _outgoingQueue = <Map<String, dynamic>>[];

  Timer? _pingTimer;
  int _reconnectAttempts = 0;
  bool _manuallyClosed = false;

  Stream<Map<String, dynamic>> get stream => _incoming.stream;
  Stream<WsStatus> get status => _status.stream;

  WsClient(this.url);

  void connect() {
    _manuallyClosed = false;
    _open();
  }

  void _open() {
    _status.add(WsStatus.connecting);
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      print("Connected to $url");
      _status.add(WsStatus.connected);
      _reconnectAttempts = 0;
      _flushQueue();

      _pingTimer?.cancel();
      _pingTimer = Timer.periodic(AppConfig.wsPingInterval, (_) {
        send({"type": "ping", "ts": DateTime.now().toIso8601String()});
      });

      _channel!.stream.listen(
        (event) {
          try {
            final data = event is String
                ? jsonDecode(event)
                : event as Map<String, dynamic>;
            _incoming.add(Map<String, dynamic>.from(data));
          } catch (_) {}
        },
        onDone: _handleDisconnect,
        onError: (_) => _handleDisconnect(),
      );
    } catch (_) {
      _handleDisconnect();
    }
  }

  void _handleDisconnect() {
    _status.add(WsStatus.disconnected);
    _pingTimer?.cancel();
    _channel = null;

    if (_manuallyClosed) return;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectAttempts++;
    final min = AppConfig.wsReconnectMin.inMilliseconds;
    final max = AppConfig.wsReconnectMax.inMilliseconds;
    final backoff = min * pow(2, _reconnectAttempts).toInt();
    final delay = Duration(milliseconds: min ~/ 2 + Random().nextInt(800));
    Future.delayed(delay, () => _open());
  }

  void _flushQueue() {
    for (final msg in List<Map<String, dynamic>>.from(_outgoingQueue)) {
      _sendRaw(msg);
    }
    _outgoingQueue.clear();
  }

  void send(Map<String, dynamic> msg) {
    if (_channel == null) {
      _outgoingQueue.add(msg);
    } else {
      _sendRaw(msg);
    }
  }

  void _sendRaw(Map<String, dynamic> msg) {
    _channel?.sink.add(jsonEncode(msg));
  }

  void close() {
    _manuallyClosed = true;
    _pingTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    close();
    _incoming.close();
    _status.close();
  }
}

enum WsStatus { connecting, connected, disconnected }
