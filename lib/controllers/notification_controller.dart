import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../repositories/sales_repository.dart';
import '../repositories/product_repository.dart';
import '../models/sale_model.dart';
import '../models/product_model.dart';
import '../core/errors/error_handler.dart';

class AppNotification {
  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final DateTime createdAt;

  AppNotification({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
    required this.createdAt,
  });

  /// Temps relatif calculé dynamiquement au moment de l'affichage
  String get relativeTime {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inSeconds < 60) {
      return 'À l\'instant';
    } else if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return 'Il y a $m min';
    } else if (diff.inHours < 24) {
      final h = diff.inHours;
      return 'Il y a $h heure${h > 1 ? 's' : ''}';
    } else if (diff.inDays < 7) {
      final d = diff.inDays;
      return 'Il y a $d jour${d > 1 ? 's' : ''}';
    } else {
      return '${createdAt.day.toString().padLeft(2, '0')}/'
          '${createdAt.month.toString().padLeft(2, '0')}/'
          '${createdAt.year}';
    }
  }
}

class NotificationController extends GetxController {
  final SalesRepository _salesRepository = SalesRepository();
  final ProductRepository _productRepository = ProductRepository();

  final RxList<AppNotification> notifications = <AppNotification>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    try {
      isLoading.value = true;
      error.value = '';

      final List<AppNotification> result = [];

      // Charger ventes et produits en parallèle
      final results = await Future.wait([
        _salesRepository.getAllSales(),
        _productRepository.getAllProducts(),
      ]);

      final List<SaleModel> salesList = results[0] as List<SaleModel>;
      final List<ProductModel> products = results[1] as List<ProductModel>;

      // Créer une map pour une recherche rapide des noms
      final productMap = {for (var p in products) p.id: p.name};

      // Notifications pour les ventes récentes (les 10 dernières)
      final recentSales = salesList.take(10).toList();
      for (final sale in recentSales) {
        final productName =
            sale.productName ??
            productMap[sale.productId] ??
            'Produit #${sale.productId}';
        result.add(
          AppNotification(
            title: 'Nouvelle Vente',
            message:
                'Vente #${sale.id} — $productName × ${sale.quantity} = ${sale.totalPrice.toStringAsFixed(0)} FCFA',
            icon: Icons.check_circle_outline_rounded,
            color: Colors.green,
            createdAt: sale.createdAt,
          ),
        );
      }

      // Notifications pour les produits en rupture de stock
      final outOfStock = products.where((p) => p.quantityInStock == 0).toList();
      for (final product in outOfStock) {
        result.add(
          AppNotification(
            title: 'Alerte Stock',
            message: 'Le produit "${product.name}" est en rupture de stock.',
            icon: Icons.warning_amber_rounded,
            color: Colors.orange,
            createdAt:
                product
                    .createdAt, // date de création du produit comme approximation
          ),
        );
      }

      // Notifications pour les produits avec stock faible (≤ 5)
      final lowStock =
          products
              .where((p) => p.quantityInStock > 0 && p.quantityInStock <= 5)
              .toList();
      for (final product in lowStock) {
        result.add(
          AppNotification(
            title: 'Stock Faible',
            message:
                'Le produit "${product.name}" n\'a plus que ${product.quantityInStock} unité(s) en stock.',
            icon: Icons.inventory_2_outlined,
            color: Colors.deepOrange,
            createdAt: DateTime.now(), // Alerte courante
          ),
        );
      }

      // Trier par date décroissante (plus récent en premier)
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      notifications.value = result;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
    }
  }
}
