import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controllers/dashboard_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../config/routes.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart' as app_error;
import '../../widgets/dashboard/modern_stats_card.dart';
import '../../widgets/dashboard/modern_chart_card.dart';
import '../../widgets/common/modern_search_bar.dart';
import '../../widgets/dashboard/welcome_banner.dart';
import '../../widgets/common/header_custum.dart';
import '../../controllers/theme_controller.dart';
import '../../config/theme.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardController = Get.put(DashboardController());
    final authController = Get.find<AuthController>();
    final themeController = Get.find<ThemeController>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: _buildDrawer(context, authController),
      body: Stack(
        children: [
          // Arrière-plan Tech Bleu (Fixe en haut)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height:
                380.h, // Hauteur suffisante pour couvrir le header et la salutation
            child: const TechHeaderBackground(child: SizedBox()),
          ),

          // Contenu principal
          SafeArea(
            child: Column(
              children: [
                // AppBar (Fixe)
                _buildCustomAppBar(context, authController, themeController),

                // Contenu défilant
                Expanded(
                  child: Obx(() {
                    if (dashboardController.isLoading.value &&
                        dashboardController.dashboardStats.value == null) {
                      return const LoadingWidget();
                    }

                    if (dashboardController.error.value.isNotEmpty &&
                        dashboardController.dashboardStats.value == null) {
                      return app_error.AppErrorWidget(
                        message: dashboardController.error.value,
                        onRetry: dashboardController.loadDashboardData,
                      );
                    }

                    final stats = dashboardController.dashboardStats.value;
                    if (stats == null) {
                      return const Center(
                        child: Text('Aucune donnée disponible'),
                      );
                    }

                    final user = authController.currentUser.value;
                    final userName =
                        user?.name ?? user?.username ?? 'Utilisateur';
                    final capitalizedName =
                        userName.isNotEmpty
                            ? userName[0].toUpperCase() + userName.substring(1)
                            : 'Utilisateur';

                    return RefreshIndicator(
                      onRefresh: dashboardController.loadDashboardData,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.zero, // Padding géré à l'intérieur
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Salutation (Sur fond bleu)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 10.h,
                              ),
                              child: _buildGreetingSection(
                                    context,
                                    capitalizedName,
                                  )
                                  .animate()
                                  .fadeIn(duration: 300.ms)
                                  .slideY(begin: -0.1),
                            ),

                            SizedBox(height: 20.h),

                            // Section Blanche (commence à partir de Total Balance)
                            Container(
                              decoration: BoxDecoration(
                                color:
                                    Theme.of(context).scaffoldBackgroundColor,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(30.r),
                                ),
                              ),
                              padding: EdgeInsets.all(20.w),
                              child: Column(
                                children: [
                                  // Total Balance / CA Total
                                  _buildTotalBalanceCard(context, stats)
                                      .animate()
                                      .fadeIn(duration: 300.ms, delay: 300.ms)
                                      .scale(begin: const Offset(0.95, 0.95)),

                                  SizedBox(height: 20.h),

                                  // Cartes de statistiques
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ModernStatsCard(
                                              title: 'Ventes',
                                              value:
                                                  '${stats.dailyStats.totalSales}',
                                              icon: Icons.shopping_cart_rounded,
                                              color: const Color(0xFF6366F1),
                                              subtitle: 'Aujourd\'hui',
                                            )
                                            .animate()
                                            .fadeIn(
                                              duration: 300.ms,
                                              delay: 400.ms,
                                            )
                                            .slideX(begin: -0.1),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: ModernStatsCard(
                                              title: 'Rupture',
                                              value:
                                                  '${stats.outOfStockProducts}',
                                              icon: Icons.warning_rounded,
                                              color: const Color(0xFFEF4444),
                                              subtitle: 'Produits',
                                            )
                                            .animate()
                                            .fadeIn(
                                              duration: 300.ms,
                                              delay: 500.ms,
                                            )
                                            .slideX(begin: 0.1),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 24.h),

                                  // Graphique des ventes
                                  _buildOverviewChart(
                                        context,
                                        dashboardController,
                                      )
                                      .animate()
                                      .fadeIn(duration: 300.ms, delay: 600.ms)
                                      .slideY(begin: 0.1),

                                  SizedBox(height: 24.h),

                                  // Actions rapides
                                  _buildQuickActions(context)
                                      .animate()
                                      .fadeIn(duration: 300.ms, delay: 700.ms)
                                      .slideY(begin: 0.1),

                                  // Espace supplémentaire pour le scroll
                                  SizedBox(height: 40.h),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar(
    BuildContext context,
    AuthController authController,
    ThemeController themeController,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Use Builder to get a context under the Scaffold
          Builder(
            builder:
                (context) => IconButton(
                  icon: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: const Icon(Icons.menu_rounded, color: Colors.white),
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
          ),
          Text(
            'Tableau de bord',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 20.sp,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: Obx(
                  () => Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      themeController.isDarkMode.value
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ),
                onPressed: themeController.toggleTheme,
              ),
              SizedBox(width: 8.w),
              Stack(
                children: [
                  IconButton(
                    icon: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: const Icon(
                        Icons.notifications_outlined,
                        color: Colors.white,
                      ),
                    ),
                    onPressed: () => Get.toNamed(AppRoutes.notifications),
                  ),
                  Positioned(
                    right: 8.w,
                    top: 8.h,
                    child: Container(
                      width: 8.w,
                      height: 8.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingSection(BuildContext context, String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello $userName ! 👋',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white, // Sur fond bleu
            fontSize: 28.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          _getGreetingMessage(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white.withOpacity(0.9), // Sur fond bleu
            fontSize: 14.sp,
          ),
        ),
      ],
    );
  }

  String _getGreetingMessage() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Bonne matinée';
    } else if (hour < 18) {
      return 'Bon après-midi';
    } else {
      return 'Bonne soirée';
    }
  }

  Widget _buildTotalBalanceCard(BuildContext context, dynamic stats) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: double.infinity,
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          gradient:
              isDark
                  ? const LinearGradient(
                    colors: [
                      Color(0xFF1E293B),
                      Color(0xFF0F172A),
                    ], // Dark gradient
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : LinearGradient(
                    colors: [AppTheme.primaryBlue, AppTheme.primaryBlueDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color:
                  isDark
                      ? Colors.black.withOpacity(0.2)
                      : AppTheme.primaryBlue.withOpacity(0.3),
              blurRadius: 20.r,
              offset: Offset(0, 10.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Chiffre d\'affaires du jour',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16.sp,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    'Aujourd\'hui',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  Formatters.formatPrice(stats.dailyStats.totalRevenue),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 32.sp,
                  ),
                ),
                SizedBox(width: 10.w),
              ],
            ),
            SizedBox(height: 4.h),
            Text(
              'Ventes enregistrées aujourd\'hui',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewChart(
    BuildContext context,
    DashboardController controller,
  ) {
    // Créer des données pour les 7 derniers jours
    final now = DateTime.now();
    final chartData =
        controller.weeklySales.asMap().entries.map((entry) {
          final index = entry.key;
          final value = entry.value;
          final date = now.subtract(Duration(days: 6 - index));
          final dayLabel = _getDayLabel(date);
          return ChartDataPoint(label: dayLabel, value: value, isPrimary: true);
        }).toList();

    return ModernChartCard(
      title: 'Vue d\'ensemble',
      dataPoints: chartData,
      primaryColor: const Color(0xFF6366F1),
      secondaryColor: const Color(0xFFA78BFA),
      periodLabel: '7 jours',
    );
  }

  String _getDayLabel(DateTime date) {
    final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return days[date.weekday - 1];
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Actions rapides',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 20.sp,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'Voir tout',
                style: TextStyle(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          childAspectRatio: 1.1,
          children: [
            _buildQuickActionCard(
              context,
              'Produits',
              Icons.inventory_2_rounded,
              const Color(0xFF6366F1),
              () => Get.toNamed(AppRoutes.products),
            ),
            _buildQuickActionCard(
              context,
              'Catégories',
              Icons.category_rounded,
              const Color(0xFF8B5CF6),
              () => Get.toNamed(AppRoutes.categories),
            ),
            _buildQuickActionCard(
              context,
              'Stock',
              Icons.add_circle_rounded,
              const Color(0xFF10B981),
              () => Get.toNamed(AppRoutes.stockIn),
            ),
            _buildQuickActionCard(
              context,
              'Ventes',
              Icons.shopping_bag_rounded,
              const Color(0xFFF59E0B),
              () => Get.toNamed(AppRoutes.salesHistory),
            ),
            _buildQuickActionCard(
              context,
              'Historique',
              Icons.history_rounded,
              const Color(0xFF06B6D4),
              () => Get.toNamed(AppRoutes.stockHistory),
            ),
            _buildQuickActionCard(
              context,
              'Statistiques',
              Icons.bar_chart_rounded,
              const Color(0xFFEC4899),
              () => Get.toNamed(AppRoutes.salesStats),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 12.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthController authController) {
    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          // Header du drawer - Profil utilisateur amélioré
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Obx(() {
                  final user = authController.currentUser.value;
                  final userName = user?.name ?? user?.username ?? 'Admin';
                  final subText = user?.email ?? user?.username ?? '';
                  final initials = _getInitials(userName);

                  return Row(
                    children: [
                      // Avatar avec initiales
                      Container(
                        width: 64.w,
                        height: 64.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 2.w,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      // Informations utilisateur
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatUserName(userName),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            // SizedBox(height: 4.h),
                            // Text(
                            //   subText,
                            //   style: TextStyle(
                            //     color: Colors.white.withOpacity(0.85),
                            //     fontSize: 12.sp,
                            //   ),
                            //   overflow: TextOverflow.ellipsis,
                            // ),
                            SizedBox(height: 8.h),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Text(
                                'Gerant',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),

          // Menu items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerItem(
                  context,
                  Icons.dashboard_rounded,
                  'Tableau de bord',
                  AppTheme.primaryBlue,
                  () {
                    Get.back();
                    Get.toNamed(AppRoutes.dashboard);
                  },
                ),
                _drawerItem(
                  context,
                  Icons.inventory_2_rounded,
                  'Produits',
                  const Color(0xFF6366F1),
                  () {
                    Get.back();
                    Get.toNamed(AppRoutes.products);
                  },
                ),
                _drawerItem(
                  context,
                  Icons.category_rounded,
                  'Catégories',
                  const Color(0xFF8B5CF6),
                  () {
                    Get.back();
                    Get.toNamed(AppRoutes.categories);
                  },
                ),
                Divider(height: 32.h),
                _drawerItem(
                  context,
                  Icons.add_circle_rounded,
                  'Entrée de stock',
                  const Color(0xFF10B981),
                  () {
                    Get.back();
                    Get.toNamed(AppRoutes.stockIn);
                  },
                ),
                _drawerItem(
                  context,
                  Icons.remove_circle_rounded,
                  'Sortie de stock',
                  const Color(0xFFF59E0B),
                  () {
                    Get.back();
                    Get.toNamed(AppRoutes.stockOut);
                  },
                ),
                _drawerItem(
                  context,
                  Icons.history_rounded,
                  'Historique du stock',
                  const Color(0xFF06B6D4),
                  () {
                    Get.back();
                    Get.toNamed(AppRoutes.stockHistory);
                  },
                ),
                Divider(height: 32.h),
                _drawerItem(
                  context,
                  Icons.shopping_bag_rounded,
                  'Historique des ventes',
                  const Color(0xFFEC4899),
                  () {
                    Get.back();
                    Get.toNamed(AppRoutes.salesHistory);
                  },
                ),
                _drawerItem(
                  context,
                  Icons.bar_chart_rounded,
                  'Statistiques',
                  const Color(0xFF6366F1),
                  () {
                    Get.back();
                    Get.toNamed(AppRoutes.salesStats);
                  },
                ),
              ],
            ),
          ),

          // Footer avec déconnexion
          Container(
            padding: EdgeInsets.all(20.w),
            child: _drawerItem(
              context,
              Icons.logout_rounded,
              'Déconnexion',
              const Color(0xFFEF4444),
              () {
                Get.back();
                authController.logout();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(icon, color: color, size: 24.sp),
      ),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 16.sp,
        ),
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
    );
  }

  /// Obtient les initiales du nom d'utilisateur
  String _getInitials(String userName) {
    if (userName.isEmpty) return 'U';
    final parts = userName.split(RegExp(r'[\s._-]+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return userName[0].toUpperCase();
  }

  /// Formate le nom d'utilisateur en majuscules
  String _formatUserName(String userName) {
    if (userName.isEmpty) return 'Utilisateur';
    return userName
        .split(RegExp(r'[\s._-]+'))
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}
