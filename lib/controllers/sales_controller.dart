import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../repositories/sales_repository.dart';
import '../repositories/product_repository.dart';
import '../models/sale_model.dart';
import '../models/product_model.dart';
import '../core/errors/error_handler.dart';
import '../core/services/invoice_download_service.dart';
import 'notification_controller.dart';

class SalesController extends GetxController {
  final SalesRepository _repository = SalesRepository();
  final ProductRepository _productRepository = ProductRepository();

  final RxList<SaleModel> sales = <SaleModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxBool isDownloadingInvoice = false.obs;
  final RxString downloadError = ''.obs;

  // Form Controllers
  late final TextEditingController quantityController;
  late final TextEditingController unitPriceController;

  @override
  void onInit() {
    super.onInit();
    quantityController = TextEditingController();
    unitPriceController = TextEditingController();
    loadSales();
  }

  void clearForm() {
    quantityController.clear();
    unitPriceController.clear();
  }

  @override
  void onClose() {
    quantityController.dispose();
    unitPriceController.dispose();
    super.onClose();
  }

  /// Charge toutes les ventes et enrichit avec les noms des produits
  Future<void> loadSales() async {
    try {
      isLoading.value = true;
      error.value = '';

      // Charger les ventes et les produits en parallèle pour la correspondance
      final results = await Future.wait([
        _repository.getAllSales(),
        _productRepository.getAllProducts(),
      ]);

      final List<SaleModel> fetchedSales = results[0] as List<SaleModel>;
      final List<ProductModel> products = results[1] as List<ProductModel>;

      // Créer une map pour une recherche rapide des noms
      final productMap = {for (var p in products) p.id: p.name};

      // Enrichir les ventes avec les noms des produits si manquants
      final enrichedSales =
          fetchedSales.map((sale) {
            if (sale.productName == null || sale.productName!.isEmpty) {
              return SaleModel(
                id: sale.id,
                productId: sale.productId,
                quantity: sale.quantity,
                unitPrice: sale.unitPrice,
                totalPrice: sale.totalPrice,
                createdAt: sale.createdAt,
                productName:
                    productMap[sale.productId.toString()] ??
                    productMap[sale.productId] ??
                    'Produit #${sale.productId}',
              );
            }
            return sale;
          }).toList();

      sales.value = enrichedSales;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      print('❌ [SalesController] Error loading sales: $e');
    }
  }

  /// Crée une nouvelle vente
  Future<bool> createSale({
    required int productId,
    required int quantity,
    double? unitPrice,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';
      final sale = await _repository.createSale(
        productId: productId,
        quantity: quantity,
        unitPrice: unitPrice,
      );
      sales.insert(0, sale);
      clearForm();
      isLoading.value = false;
      // Rafraîchir les notifications
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().loadNotifications();
      }
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      return false;
    }
  }

  /// Exporte la facture d'une vente
  Future<Uint8List?> exportInvoice(int saleId) async {
    try {
      isLoading.value = true;
      error.value = '';
      final invoice = await _repository.exportInvoice(saleId);
      isLoading.value = false;
      return invoice;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      return null;
    }
  }

  /// Télécharge et sauvegarde la facture avec gestion complète
  /// Retourne true si succès, false si erreur
  Future<bool> downloadAndSaveInvoice(int saleId) async {
    try {
      isDownloadingInvoice.value = true;
      downloadError.value = '';

      // Récupère les données de la facture
      final invoiceData = await _repository.exportInvoice(saleId);

      // Sauvegarde la facture dans le dossier défini
      final savedPath = await InvoiceDownloadService.saveInvoice(
        invoiceData: invoiceData,
        saleId: saleId,
      );

      isDownloadingInvoice.value = false;

      if (savedPath != null) {
        return true;
      } else {
        downloadError.value = 'Impossible de sauvegarder la facture';
        return false;
      }
    } catch (e) {
      isDownloadingInvoice.value = false;
      downloadError.value = ErrorHandler.getErrorMessage(e);
      return false;
    }
  }

  /// Obtient le nom formaté de la facture
  String getInvoiceFileName(int saleId) {
    return InvoiceDownloadService.generateInvoiceFileName(saleId);
  }
}
