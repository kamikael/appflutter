import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';
import '../constants/constants.dart';
import '../services/local_storage_service.dart';

final _logger = Logger();

Dio createDioClient() {
  final baseUrl = dotenv.env['BACKEND_URL'] ?? 'http://localhost:3000';

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      headers: {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(_AuthInterceptor(dio));

  return dio;
}

// ─────────────────────────────────────────
// Intercepteur : injecte le token + gère le refresh auto
// ─────────────────────────────────────────
class _AuthInterceptor extends Interceptor {
  final Dio dio;
  bool _isRefreshing = false;

  _AuthInterceptor(this.dio);

  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    final token = await LocalStorageService.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {
    // Token expiré → on tente un refresh automatique
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;

      try {
        final refreshToken = await LocalStorageService.getRefreshToken();
        if (refreshToken == null) {
          _isRefreshing = false;
          return handler.next(err);
        }

        // Appel refresh avec une instance Dio séparée (sans intercepteur)
        final refreshDio = Dio(
          BaseOptions(baseUrl: dio.options.baseUrl),
        );
        final response = await refreshDio.post(
          '/auth/refresh',
          data: {'refreshToken': refreshToken},
        );

        final newAccessToken = response.data['data']['accessToken'];
        final newRefreshToken = response.data['data']['refreshToken'];

        // Sauvegarder les nouveaux tokens
        await LocalStorageService.saveAccessToken(newAccessToken);
        await LocalStorageService.saveRefreshToken(newRefreshToken);

        // Rejouer la requête originale avec le nouveau token
        err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        final retryResponse = await dio.fetch(err.requestOptions);

        _isRefreshing = false;
        return handler.resolve(retryResponse);
      } catch (e) {
        _isRefreshing = false;
        _logger.e('Refresh token failed: $e');
        // Refresh échoué → on laisse passer l'erreur 401
        // Le provider gérera la déconnexion
        return handler.next(err);
      }
    }

    handler.next(err);
  }
}