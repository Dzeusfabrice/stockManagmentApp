import 'package:dio/dio.dart';
import 'exceptions.dart';

class ErrorHandler {
  static AppException handleError(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    } else if (error is AppException) {
      return error;
    } else {
      return AppException('Une erreur inattendue s\'est produite');
    }
  }

  static AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          'Délai d\'attente dépassé. Vérifiez votre connexion internet.',
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String? message;

        if (data is Map) {
          message = data['message']?.toString() ?? data['error']?.toString();
        } else if (data is String) {
          message = data;
        }

        message ??= 'Une erreur s\'est produite ($statusCode)';

        switch (statusCode) {
          case 401:
            return AuthenticationException(
              'Session expirée. Veuillez vous reconnecter.',
              401,
            );
          case 403:
            return AuthenticationException('Accès refusé.', 403);
          case 404:
            return NotFoundException('Ressource non trouvée.', 404);
          case 500:
          case 502:
          case 503:
            return ServerException(
              'Erreur serveur. Veuillez réessayer plus tard.',
              statusCode,
            );
          default:
            return AppException(message, statusCode);
        }

      case DioExceptionType.cancel:
        return NetworkException('Requête annulée');

      case DioExceptionType.unknown:
      default:
        if (error.message?.contains('SocketException') == true) {
          return NetworkException(
            'Pas de connexion internet. Vérifiez votre connexion.',
          );
        }
        return NetworkException('Erreur de connexion. Veuillez réessayer.');
    }
  }

  static String getErrorMessage(dynamic error) {
    return handleError(error).message;
  }
}
