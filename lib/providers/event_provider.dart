import 'package:flutter/foundation.dart';
import '../core/models/models.dart';
import '../core/services/api_service.dart';
import '../core/services/socket_service.dart';
import 'auth_provider.dart';

class EventProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final SocketService _socket = SocketService();

  List<Event> _events = [];
  bool _isLoading = false;
  String? _errorMessage;
  AuthProvider? _authProvider;

  // ─── Getters ─────────────────────────────────────
  List<Event> get events => _events;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─────────────────────────────────────────────────
  // Appelé par ProxyProvider quand AuthProvider change
  // ─────────────────────────────────────────────────
  void updateAuth(AuthProvider authProvider) {
    final wasAuthenticated = _authProvider?.isAuthenticated ?? false;
    _authProvider = authProvider;

    if (!wasAuthenticated && authProvider.isAuthenticated) {
      loadEvents();
      _subscribeToSocket();
    }

    if (wasAuthenticated && !authProvider.isAuthenticated) {
      _unsubscribeFromSocket();
      _events = [];
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────
  // WebSocket
  // ─────────────────────────────────────────────────
  void _subscribeToSocket() {
    _socket.on('event:created', (data) {
      try {
        final newEvent = Event.fromJson(Map<String, dynamic>.from(data));
        final exists = _events.any((e) => e.id == newEvent.id);
        if (!exists) {
          _events.insert(0, newEvent);
          notifyListeners();
        }
      } catch (e) {}
    });

    _socket.on('event:updated', (data) {
      try {
        final updatedEvent = Event.fromJson(Map<String, dynamic>.from(data));
        _replaceEvent(updatedEvent);
      } catch (e) {}
    });

    _socket.on('event:deleted', (data) {
      try {
        final eventId = data['id'] as String;
        _events.removeWhere((e) => e.id == eventId);
        notifyListeners();
      } catch (e) {}
    });
  }

  void _unsubscribeFromSocket() {
    _socket.off('event:created');
    _socket.off('event:updated');
    _socket.off('event:deleted');
  }

  // ─────────────────────────────────────────────────
  // Charger les événements
  // ─────────────────────────────────────────────────
  Future<void> loadEvents() async {
    _setLoading(true);
    try {
      _events = await _api.getEvents();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = _parseError(e);
    } finally {
      _setLoading(false);
    }
  }

  // ─────────────────────────────────────────────────
  // Créer un événement
  // ─────────────────────────────────────────────────
  Future<bool> createEvent({
    required String title,
    required String description,
    DateTime? date,
  }) async {
    try {
      final newEvent = await _api.createEvent(
        title: title,
        description: description,
        date: date,
      );
      final exists = _events.any((e) => e.id == newEvent.id);
      if (!exists) {
        _events.insert(0, newEvent);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      notifyListeners();
      return false;
    }
  }

  // ─────────────────────────────────────────────────
  // Rejoindre un événement
  // ─────────────────────────────────────────────────
  Future<bool> joinEvent(String eventId) async {
    try {
      final updatedEvent = await _api.joinEvent(eventId);
      _replaceEvent(updatedEvent);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      notifyListeners();
      return false;
    }
  }

  // ─────────────────────────────────────────────────
  // Quitter un événement
  // ─────────────────────────────────────────────────
  Future<bool> leaveEvent(String eventId) async {
    try {
      final updatedEvent = await _api.leaveEvent(eventId);
      _replaceEvent(updatedEvent);
      return true;
    } catch (e) {
      _errorMessage = _parseError(e);
      notifyListeners();
      return false;
    }
  }

  // ─── Helpers privés ──────────────────────────────
  void _replaceEvent(Event updatedEvent) {
    final index = _events.indexWhere((e) => e.id == updatedEvent.id);
    if (index != -1) {
      _events[index] = updatedEvent;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _parseError(dynamic e) {
    final msg = e.toString();
    if (msg.contains('401')) return 'Session expirée, reconnectez-vous';
    if (msg.contains('404')) return 'Événement introuvable';
    if (msg.contains('connection')) return 'Vérifiez votre connexion internet';
    return 'Une erreur est survenue';
  }
}