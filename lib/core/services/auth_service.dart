import 'package:flutter/foundation.dart';
import '../network/api_client.dart';
import '../constants/api_constants.dart';
import '../services/storage_service.dart';
import '../errors/exceptions.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.login,
        data: {'username': username, 'password': password},
      );

      final data = response.data;
      if (data != null) {
        if (data is Map<String, dynamic>) {
          return data;
        } else if (data is Map) {
          return Map<String, dynamic>.from(data);
        } else {
          // Si c'est une liste ou autre, on essaye de l'envelopper ou on râle
          return {'success': true, 'data': data};
        }
      } else {
        throw AuthenticationException('Échec de la connexion: Données vides');
      }
    } catch (e) {
      debugPrint('[AuthServiceError] Login Error: $e');
      throw AuthenticationException(e.toString());
    }
  }

  Future<Map<String, dynamic>> register(
    String username,
    String password,
  ) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.register,
        data: {'username': username, 'password': password},
      );

      final data = response.data;
      if (data != null) {
        if (data is Map<String, dynamic>) {
          return data;
        } else if (data is Map) {
          return Map<String, dynamic>.from(data);
        } else {
          return {'success': true, 'data': data};
        }
      } else {
        throw AuthenticationException('Échec de l\'inscription: Données vides');
      }
    } catch (e) {
      debugPrint('[AuthServiceError] Register Error: $e');
      throw AuthenticationException(e.toString());
    }
  }

  Future<void> resetPassword(String email) async {
    // Note: If your custom backend doesn't support this yet, you can keep it empty or implement it.
    // For now, let's keep it as a placeholder.
    debugPrint('Reset password requested for $email');
  }

  Future<void> logout() async {
    await StorageService.removeToken();
  }

  String? getAccessToken() {
    return StorageService.getToken();
  }

  bool isAuthenticated() {
    final token = StorageService.getToken();
    return token != null && token.isNotEmpty;
  }
}
