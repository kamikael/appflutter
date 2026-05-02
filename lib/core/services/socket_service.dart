import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:logger/logger.dart';

final _logger = Logger();

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool get isConnected => _socket?.connected ?? false;

  // ── Connexion ────────────────────────────────────
  void connect(String accessToken) {
    if (isConnected) return;

    final baseUrl = dotenv.env['BACKEND_URL'] ?? 'http://localhost:3000';

    _socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': accessToken})
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      _logger.i('WebSocket connecté');
    });

    _socket!.onDisconnect((_) {
      _logger.w('WebSocket déconnecté');
    });

    _socket!.onConnectError((err) {
      _logger.e('WebSocket erreur connexion: $err');
    });
  }

  // ── Déconnexion ──────────────────────────────────
  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  // ── Écouter un événement ─────────────────────────
  void on(String event, Function(dynamic) handler) {
    _socket?.on(event, handler);
  }

  // ── Arrêter d'écouter ────────────────────────────
  void off(String event) {
    _socket?.off(event);
  }
}