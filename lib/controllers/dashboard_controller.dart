import 'package:get/get.dart';
import '../repositories/sales_repository.dart';
import '../repositories/product_repository.dart';
import '../models/dashboard_stats_model.dart';
import '../models/sales_stats_model.dart';
import '../models/product_model.dart';
import '../models/sale_model.dart';
import '../core/errors/error_handler.dart';

class DashboardController extends GetxController {
  final SalesRepository _salesRepository = SalesRepository();
  final ProductRepository _productRepository = ProductRepository();

  final Rxn<DashboardStatsModel> dashboardStats = Rxn<DashboardStatsModel>();
  final RxList<ProductModel> outOfStockProducts = <ProductModel>[].obs;
  final RxList<SaleModel> recentSales = <SaleModel>[].obs;
  final RxDouble revenue = 0.0.obs;
  final RxInt sales = 0.obs;
  final RxList<double> weeklySales = <double>[0, 0, 0, 0, 0, 0, 0].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      // Charger toutes les ventes pour calculer les statistiques
      final allSales = await _salesRepository.getAllSales();
      recentSales.value = allSales.take(10).toList();
      
      // Calculer les statistiques quotidiennes
      final today = DateTime.now();
      final todaySales = allSales.where((sale) {
        return sale.createdAt.year == today.year &&
            sale.createdAt.month == today.month &&
            sale.createdAt.day == today.day;
      }).toList();
      
      final totalSalesToday = todaySales.length;
      final totalRevenueToday = todaySales.fold<double>(
        0.0,
        (sum, sale) => sum + sale.totalPrice,
      );

      // Mettre à jour les observables pour l'UI
      sales.value = totalSalesToday;
      revenue.value = totalRevenueToday;

      // Calcul des revenus des 7 derniers jours
      final List<double> week = List<double>.filled(7, 0.0);
      for (final sale in allSales) {
        final diff = DateTime.now().difference(sale.createdAt).inDays;
        if (diff >= 0 && diff < 7) {
          // index 6 = aujourd'hui, index 0 = il y a 6 jours
          final idx = 6 - diff;
          week[idx] = week[idx] + sale.totalPrice;
        }
      }
      weeklySales.value = week;
      
      // Charger tous les produits pour trouver ceux en rupture
      final products = await _productRepository.getAllProducts();
      final outOfStock = products.where((p) => p.quantityInStock == 0).toList();
      
      // Créer le modèle de dashboard avec les statistiques calculées
      dashboardStats.value = DashboardStatsModel(
        dailyStats: SalesStatsModel(
          totalSales: totalSalesToday,
          totalRevenue: totalRevenueToday,
          topProducts: [],
        ),
        outOfStockProducts: outOfStock.length,
        topProducts: [], // Peut être calculé à partir des ventes si nécessaire
      );
      
      outOfStockProducts.value = outOfStock;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      // error.value = ErrorHandler.getErrorMessage(e);
    }
  }

  // NOTE: helper removed — we now construct SalesStatsModel directly
}
