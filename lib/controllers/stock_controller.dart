import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../repositories/stock_repository.dart';
import '../core/errors/error_handler.dart';
import 'dashboard_controller.dart';
import 'sales_controller.dart';
import 'product_controller.dart';
import '../models/stock_move_model.dart';
import 'notification_controller.dart';

class StockController extends GetxController {
  final StockRepository _repository = StockRepository();

  final RxMap<String, dynamic> stockStatus = <String, dynamic>{}.obs;
  final RxList<StockMoveModel> stockHistory = <StockMoveModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  // Filtrage
  final RxString selectedType = 'ALL'.obs; // 'ALL', 'IN', 'OUT'
  final RxString searchQuery = ''.obs;

  List<StockMoveModel> get filteredStockHistory {
    return stockHistory.where((move) {
      final matchesType =
          selectedType.value == 'ALL' || move.type == selectedType.value;
      final matchesSearch =
          searchQuery.value.isEmpty ||
          (move.productName?.toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              ) ??
              false);
      return matchesType && matchesSearch;
    }).toList();
  }

  // Form Controllers
  late final TextEditingController quantityController;
  late final TextEditingController noteController;

  @override
  void onInit() {
    super.onInit();
    quantityController = TextEditingController();
    noteController = TextEditingController();
    loadStockHistory();
    // loadStockStatus() is not called here because the API endpoint does not support GET /stock
    // Only POST /stock is available for updates
  }

  /// Charge l'historique du stock
  Future<void> loadStockHistory() async {
    try {
      isLoading.value = true;
      error.value = '';
      final result = await _repository.getStockHistory();
      stockHistory.value = result;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
    }
  }

  void clearForm() {
    quantityController.clear();
    noteController.clear();
  }

  @override
  void onClose() {
    quantityController.dispose();
    noteController.dispose();
    super.onClose();
  }

  /// Charge l'état du stock
  Future<void> loadStockStatus() async {
    try {
      isLoading.value = true;
      error.value = '';
      final result = await _repository.getStockStatus();
      stockStatus.value = result;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
    }
  }

  /// Met à jour le stock
  Future<bool> updateStock({
    required int productId,
    required String type, // 'IN' ou 'OUT'
    required int quantity,
    String? note = 'RAS',
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      await _repository.updateStock(
        productId: productId,
        type: type,
        quantity: quantity,
        note: note,
      );

      // Mettre à jour les autres contrôleurs pour refléter les changements
      try {
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().loadDashboardData();
        }
        if (Get.isRegistered<SalesController>()) {
          Get.find<SalesController>().loadSales();
        }
        // Also refresh product controller to update stock count in lists
        if (Get.isRegistered<ProductController>()) {
          Get.find<ProductController>().loadProducts();
        }
        // Refresh notifications to reflect new stock/sale events
        if (Get.isRegistered<NotificationController>()) {
          Get.find<NotificationController>().loadNotifications();
        }
      } catch (e) {
        print('⚠️ Erreur lors de l\'actualisation des données: $e');
      }

      clearForm();
      isLoading.value = false;
      // Ne pas retourner en arrière automatiquement si on veut rester sur la page
      // Get.back();
      // Mais ici on demande une redirection, donc on peut le gérer dans la vue
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      print('❌ [STOCK UPDATE] Erreur: ${error.value}');
      print('❌ Exception complète: $e');
      return false;
    }
  }
}
