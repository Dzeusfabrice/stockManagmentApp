import 'sales_stats_model.dart';

class DashboardStatsModel {
  final SalesStatsModel dailyStats;
  final int outOfStockProducts;
  final List<ProductSalesStat> topProducts;

  DashboardStatsModel({
    required this.dailyStats,
    required this.outOfStockProducts,
    required this.topProducts,
  });
}
