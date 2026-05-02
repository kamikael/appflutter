import 'package:flutter/foundation.dart';
import '../core/models/models.dart';
import '../core/services/api_service.dart';
import '../core/services/local_storage_service.dart';
import '../core/services/socket_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final SocketService _socket = SocketService();

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  String? _errorMessage;
  bool _isLoading = false;

  // ─── Getters ─────────────────────────────────────
  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  // ─────────────────────────────────────────────────
  // Vérifier la session au démarrage
  // ─────────────────────────────────────────────────
  Future<void> checkSession() async {
    final token = await LocalStorageService.getAccessToken();
    final user = await LocalStorageService.getUser();

    if (token != null && user != null) {
      _user = user;
      _status = AuthStatus.authenticated;
      _socket.connect(token);
    } else {
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  // ─────────────────────────────────────────────────
  // Inscription
  // ─────────────────────────────────────────────────
  Future<bool> signup({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    _setLoading(true);
    try {
      await _api.signup(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
      );
      return await login(email: email, password: password);
    } catch (e) {
      _setError(_parseError(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─────────────────────────────────────────────────
  // Connexion
  // ─────────────────────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final authResponse = await _api.login(email: email, password: password);

      await LocalStorageService.saveAccessToken(authResponse.accessToken);
      await LocalStorageService.saveRefreshToken(authResponse.refreshToken);
      await LocalStorageService.saveUser(authResponse.user);

      _user = authResponse.user;
      _status = AuthStatus.authenticated;
      _errorMessage = null;

      _socket.connect(authResponse.accessToken);

      notifyListeners();
      return true;
    } catch (e) {
      _setError(_parseError(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─────────────────────────────────────────────────
  // Déconnexion
  // ─────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      final refreshToken = await LocalStorageService.getRefreshToken();
      if (refreshToken != null) {
        await _api.logout(refreshToken: refreshToken);
      }
    } catch (_) {
    } finally {
      _socket.disconnect();
      await LocalStorageService.clearAll();
      _user = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  // ─── Helpers privés ──────────────────────────────
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _parseError(dynamic e) {
    if (e is Exception) {
      final msg = e.toString();
      if (msg.contains('409')) return 'Cet email est déjà utilisé';
      if (msg.contains('401')) return 'Email ou mot de passe incorrect';
      if (msg.contains('connection')) return 'Vérifiez votre connexion internet';
    }
    return 'Une erreur est survenue';
  }
}