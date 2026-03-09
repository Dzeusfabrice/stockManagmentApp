import 'package:dio/dio.dart' hide Response;
import 'package:dio/dio.dart' as dio_pkg show Response;
import 'package:get/get.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../errors/error_handler.dart';
import '../../controllers/auth_controller.dart';
import 'api_logger_interceptor.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.apiTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _addInterceptors();
  }

  void _addInterceptors() {
    // Intercepteur de logging pour voir les requêtes et réponses
    _dio.interceptors.add(ApiLoggerInterceptor());

    // Intercepteur pour l'authentification et la gestion des erreurs
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Ajouter le token d'authentification
          try {
            final authController = Get.find<AuthController>();
            final token = authController.accessToken;

            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (e) {
            // AuthController pas encore initialisé, continuer sans token
          }

          return handler.next(options);
        },
        onError: (error, handler) {
          // Gérer les erreurs 401 (token expiré)
          // Ne pas déclencher le logout si on est déjà sur la page de login
          // (évite la boucle infinie lors d'une reconnexion)
          final currentRoute = Get.currentRoute;
          if (error.response?.statusCode == 401 &&
              currentRoute != '/login' &&
              currentRoute != '/') {
            try {
              final authController = Get.find<AuthController>();
              authController.logout();
            } catch (e) {
              // AuthController pas disponible
            }
          }

          return handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  // Méthodes helper pour les requêtes
  Future<dio_pkg.Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ErrorHandler.handleError(e);
    }
  }

  Future<dio_pkg.Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ErrorHandler.handleError(e);
    }
  }

  Future<dio_pkg.Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ErrorHandler.handleError(e);
    }
  }

  Future<dio_pkg.Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      throw ErrorHandler.handleError(e);
    }
  }
}
