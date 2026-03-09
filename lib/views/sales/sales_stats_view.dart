import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../controllers/sales_controller.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart' as app_error;
import '../../widgets/dashboard/modern_stats_card.dart';
import '../../widgets/dashboard/modern_chart_card.dart';
import '../../core/utils/formatters.dart';
import '../../models/sales_stats_model.dart';
import '../../models/sale_model.dart';
import '../../config/theme.dart';

class SalesStatsView extends StatelessWidget {
  const SalesStatsView({super.key});

  // Calculer les statistiques quotidiennes
  SalesStatsModel _calculateDailyStats(List<SaleModel> sales) {
    final today = DateTime.now();
    final todaySales =
        sales.where((sale) {
          return sale.createdAt.year == today.year &&
              sale.createdAt.month == today.month &&
              sale.createdAt.day == today.day;
        }).toList();

    final totalRevenue = todaySales.fold<double>(
      0.0,
      (sum, sale) => sum + sale.totalPrice,
    );

    return SalesStatsModel(
      totalSales: todaySales.length,
      totalRevenue: totalRevenue,
      topProducts: [],
    );
  }

  // Calculer les statistiques hebdomadaires
  SalesStatsModel _calculateWeeklyStats(List<SaleModel> sales) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));

    final weekSales =
        sales.where((sale) {
          return sale.createdAt.isAfter(
                weekStart.subtract(const Duration(days: 1)),
              ) &&
              sale.createdAt.isBefore(weekEnd.add(const Duration(days: 1)));
        }).toList();

    final totalRevenue = weekSales.fold<double>(
      0.0,
      (sum, sale) => sum + sale.totalPrice,
    );

    return SalesStatsModel(
      totalSales: weekSales.length,
      totalRevenue: totalRevenue,
      topProducts: [],
    );
  }

  // Calculer les statistiques mensuelles
  SalesStatsModel _calculateMonthlyStats(List<SaleModel> sales) {
    final now = DateTime.now();
    final monthSales =
        sales.where((sale) {
          return sale.createdAt.year == now.year &&
              sale.createdAt.month == now.month;
        }).toList();

    final totalRevenue = monthSales.fold<double>(
      0.0,
      (sum, sale) => sum + sale.totalPrice,
    );

    // Calculer les top produits
    final productMap = <int, Map<String, dynamic>>{};
    for (final sale in monthSales) {
      final productId = sale.productId;
      if (!productMap.containsKey(productId)) {
        productMap[productId] = {
          'product_id': productId,
          'product_name': sale.productName ?? 'Produit #$productId',
          'quantity_sold': 0,
          'total_revenue': 0.0,
        };
      }
      productMap[productId]!['quantity_sold'] =
          (productMap[productId]!['quantity_sold'] as int) + sale.quantity;
      productMap[productId]!['total_revenue'] =
          (productMap[productId]!['total_revenue'] as double) + sale.totalPrice;
    }

    final topProducts =
        productMap.values
            .map(
              (p) => ProductSalesStat(
                productId: p['product_id'] as int,
                productName: p['product_name'] as String,
                quantitySold: p['quantity_sold'] as int,
                totalRevenue: p['total_revenue'] as double,
              ),
            )
            .toList()
          ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

    return SalesStatsModel(
      totalSales: monthSales.length,
      totalRevenue: totalRevenue,
      topProducts: topProducts.take(5).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SalesController());

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              color: Theme.of(context).iconTheme.color,
              size: 18.sp,
            ),
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Statistiques',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontSize: 20.sp,
          ),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.refresh,
                color: Theme.of(context).iconTheme.color,
                size: 24.sp,
              ),
            ),
            onPressed: controller.loadSales,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.sales.isEmpty) {
          return const LoadingWidget();
        }

        if (controller.error.value.isNotEmpty && controller.sales.isEmpty) {
          return app_error.AppErrorWidget(
            message: controller.error.value,
            onRetry: controller.loadSales,
          );
        }

        // Calculer les statistiques directement à partir des ventes
        final dailyStats = _calculateDailyStats(controller.sales);
        final monthlyStats = _calculateMonthlyStats(controller.sales);

        // Créer des données pour les 6 derniers mois
        final now = DateTime.now();
        final chartData = <ChartDataPoint>[];
        for (int i = 5; i >= 0; i--) {
          final month = DateTime(now.year, now.month - i, 1);
          final monthSales =
              controller.sales.where((sale) {
                return sale.createdAt.year == month.year &&
                    sale.createdAt.month == month.month;
              }).toList();

          final revenue = monthSales.fold<double>(
            0.0,
            (sum, sale) => sum + sale.totalPrice,
          );

          chartData.add(
            ChartDataPoint(
              label: _getMonthLabel(month),
              value: revenue,
              isPrimary: true,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadSales,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Total Balance Card
                _buildTotalBalanceCard(
                  context,
                  monthlyStats,
                ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),

                SizedBox(height: 24.h),

                // Overview Chart
                ModernChartCard(
                      title: 'Vue d\'ensemble',
                      dataPoints: chartData,
                      primaryColor: const Color(0xFF6366F1),
                      secondaryColor: const Color(0xFFA78BFA),
                      periodLabel: '6 mois',
                    )
                    .animate()
                    .fadeIn(duration: 300.ms, delay: 100.ms)
                    .slideY(begin: 0.1),

                SizedBox(height: 24.h),

                // Income and Expense Cards
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 180.h,
                        child: _buildIncomeExpenseCard(
                              context,
                              'Revenus',
                              monthlyStats.totalRevenue,
                              Icons.arrow_downward_rounded,
                              const Color(0xFF6366F1),
                            )
                            .animate()
                            .fadeIn(duration: 300.ms, delay: 200.ms)
                            .slideX(begin: -0.1),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: SizedBox(
                        height: 180.h,
                        child: _buildIncomeExpenseCard(
                              context,
                              'Ventes',
                              monthlyStats.totalSales.toDouble(),
                              Icons.arrow_upward_rounded,
                              const Color(0xFFA78BFA),
                            )
                            .animate()
                            .fadeIn(duration: 300.ms, delay: 300.ms)
                            .slideX(begin: 0.1),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 24.h),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTotalBalanceCard(BuildContext context, SalesStatsModel stats) {
    return SizedBox(
      width: double.infinity,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 29.w, vertical: 40.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6366F1).withOpacity(0.3),
              blurRadius: 20.r,
              offset: Offset(0, 10.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Solde total',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Formatters.formatPrice(stats.totalRevenue),
                      style: Theme.of(
                        context,
                      ).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 40.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeExpenseCard(
    BuildContext context,
    String title,
    double value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 15.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w500,
                    fontSize: 16.sp,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(icon, color: Colors.white, size: 24.sp),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title == 'Revenus'
                  ? Formatters.formatPrice(value)
                  : value.toInt().toString(),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 24.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMonthLabel(DateTime date) {
    final months = [
      'Jan',
      'Fév',
      'Mar',
      'Avr',
      'Mai',
      'Juin',
      'Juil',
      'Aoû',
      'Sep',
      'Oct',
      'Nov',
      'Déc',
    ];
    return months[date.month - 1];
  }
}
