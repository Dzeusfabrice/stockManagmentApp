import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../core/services/auth_service.dart';
import '../core/services/storage_service.dart';
import '../config/routes.dart';
import '../models/user_model.dart';
import '../core/utils/toast_helper.dart';
import 'dashboard_controller.dart';
import 'stock_controller.dart';
import 'sales_controller.dart';
import 'product_controller.dart';
import 'notification_controller.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final RxBool isAuthenticated = false.obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  String? get accessToken => _authService.getAccessToken();

  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
  }

  void _checkAuthStatus() {
    isAuthenticated.value = _authService.isAuthenticated();
    if (isAuthenticated.value) {
      // Pour l'instant on garde l'état simple.
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await _authService.login(username, password);

      if (response['success'] == false) {
        isLoading.value = false;
        error.value = response['message'] ?? 'Échec de la connexion';
        return false;
      }

      final token =
          response['token'] ?? response['access_token'] ?? response['jwt'];

      if (token != null) {
        await StorageService.saveToken(token);

        if (response['user'] != null) {
          currentUser.value = UserModel.fromJson(response['user']);
        } else {
          currentUser.value = UserModel(id: '0', username: username);
        }

        isAuthenticated.value = true;
        isLoading.value = false;
        ToastHelper.showSuccess('Connexion réussie');
        return true;
      }

      isLoading.value = false;
      error.value = 'Pas de token reçu du serveur';
      return false;
    } catch (e) {
      debugPrint('[AuthControllerError] Login Error: $e');
      isLoading.value = false;
      error.value =
          e.toString().contains('401')
              ? 'Identifiants invalides'
              : e.toString().replaceAll('Exception: ', '');
      return false;
    }
  }

  Future<bool> register(String username, String password) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await _authService.register(username, password);

      if (response['success'] == false) {
        isLoading.value = false;
        error.value = response['message'] ?? 'Échec de l\'inscription';
        return false;
      }

      // Si l'inscription réussit, on affiche le message
      ToastHelper.showSuccess(response['message'] ?? 'Inscription réussie');

      // On vérifie si un token est inclus pour connexion auto
      final token =
          response['token'] ?? response['access_token'] ?? response['jwt'];

      if (token != null) {
        await StorageService.saveToken(token);

        if (response['user'] != null) {
          currentUser.value = UserModel.fromJson(response['user']);
        } else {
          currentUser.value = UserModel(id: '0', username: username);
        }

        isAuthenticated.value = true;
        isLoading.value = false;
        return true;
      }

      // Si pas de token, on reste sur l'écran d'inscription ou on redirige vers login
      isLoading.value = false;
      return true; // Retourne true pour dire que l'inscription a réussi même sans token
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString().replaceAll('Exception: ', '');
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      isLoading.value = true;
      error.value = '';

      await _authService.resetPassword(email);

      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString().replaceAll('Exception: ', '');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _authService.logout();
      isAuthenticated.value = false;
      currentUser.value = null;
      isLoading.value = false;

      // Supprimer les controllers secondaires pour éviter les états périmés
      // lors d'une reconnexion (les vues les recréeront proprement)
      _deleteControllerIfExists('DashboardController');
      _deleteControllerIfExists('StockController');
      _deleteControllerIfExists('SalesController');
      _deleteControllerIfExists('ProductController');
      _deleteControllerIfExists('NotificationController');

      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString().replaceAll('Exception: ', '');
    }
  }

  void _deleteControllerIfExists(String tag) {
    try {
      // Utilise Get.delete pour nettoyer proprement chaque controller par son type
      switch (tag) {
        case 'DashboardController':
          if (Get.isRegistered<DashboardController>())
            Get.delete<DashboardController>();
          break;
        case 'StockController':
          if (Get.isRegistered<StockController>())
            Get.delete<StockController>();
          break;
        case 'SalesController':
          if (Get.isRegistered<SalesController>())
            Get.delete<SalesController>();
          break;
        case 'ProductController':
          if (Get.isRegistered<ProductController>())
            Get.delete<ProductController>();
          break;
        case 'NotificationController':
          if (Get.isRegistered<NotificationController>())
            Get.delete<NotificationController>();
          break;
      }
    } catch (_) {}
  }
}
