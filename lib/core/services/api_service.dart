import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/models.dart';

class ApiService {
  final Dio _dio = createDioClient();

  // ─────────────────────────────────────────
  // AUTH
  // ─────────────────────────────────────────

  /// Inscription — retourne uniquement l'user (pas de tokens)
  Future<User> signup({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    final response = await _dio.post('/auth/signup', data: {
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
    });
    return User.fromJson(response.data['data']);
  }

  /// Connexion — retourne tokens + user
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return AuthResponse.fromJson(response.data['data']);
  }

  /// Déconnexion — envoie refreshToken dans le body + accessToken en header
  Future<void> logout({required String refreshToken}) async {
    await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
  }

  // ─────────────────────────────────────────
  // EVENTS
  // ─────────────────────────────────────────

  Future<List<Event>> getEvents() async {
    final response = await _dio.get('/events');
    final List data = response.data['data'];
    return data.map((e) => Event.fromJson(e)).toList();
  }

  Future<Event> createEvent({
    required String title,
    required String description,
    DateTime? date,
  }) async {
    final response = await _dio.post('/events', data: {
      'title': title,
      'description': description,
      if (date != null) 'date': date.toUtc().toIso8601String(),
    });
    return Event.fromJson(response.data['data']);
  }

  Future<Event> joinEvent(String eventId) async {
    final response = await _dio.post('/events/$eventId/join');
    return Event.fromJson(response.data['data']);
  }

  Future<Event> leaveEvent(String eventId) async {
    final response = await _dio.delete('/events/$eventId/join');
    return Event.fromJson(response.data['data']);
  }
}