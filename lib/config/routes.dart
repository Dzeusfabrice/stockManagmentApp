import 'package:get/get.dart';
import '../views/auth/login_view.dart';
import '../views/auth/register_view.dart';
import '../views/auth/forgot_password_view.dart';
import '../views/auth/splash_view.dart';
import '../views/dashboard/dashboard_view.dart';
import '../views/categories/categories_list_view.dart';
import '../views/categories/category_form_view.dart';
import '../views/products/products_list_view.dart';
import '../views/products/product_detail_view.dart';
import '../views/products/product_form_view.dart';
import '../views/stock/stock_in_view.dart';
import '../views/stock/stock_out_view.dart';
import '../views/stock/stock_history_view.dart';
import '../views/sales/sales_history_view.dart';
import '../views/sales/sales_stats_view.dart';
import '../views/notifications/notifications_view.dart';
import 'middlewares/auth_middleware.dart';

class AppRoutes {
  // Auth
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  
  // Dashboard
  static const String dashboard = '/dashboard';
  
  // Categories
  static const String categories = '/categories';
  static const String categoryForm = '/categories/form';
  
  // Products
  static const String products = '/products';
  static const String productDetail = '/products/detail';
  static const String productForm = '/products/form';
  
  // Stock
  static const String stockIn = '/stock/in';
  static const String stockOut = '/stock/out';
  static const String stockHistory = '/stock/history';
  
  // Sales
  static const String salesHistory = '/sales/history';
  static const String salesStats = '/sales/stats';
  
  // Notifications
  static const String notifications = '/notifications';

  static List<GetPage> get routes => [
    GetPage(
      name: splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: login,
      page: () => const LoginView(),
    ),
    GetPage(
      name: register,
      page: () => const RegisterView(),
    ),
    GetPage(
      name: forgotPassword,
      page: () => const ForgotPasswordView(),
    ),
    GetPage(
      name: dashboard,
      page: () => const DashboardView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: categories,
      page: () => const CategoriesListView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: categoryForm,
      page: () => const CategoryFormView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: products,
      page: () => const ProductsListView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: productDetail,
      page: () => const ProductDetailView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: productForm,
      page: () => const ProductFormView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: stockIn,
      page: () => const StockInView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: stockOut,
      page: () => const StockOutView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: stockHistory,
      page: () => const StockHistoryView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: salesHistory,
      page: () => const SalesHistoryView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: salesStats,
      page: () => const SalesStatsView(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: notifications,
      page: () => const NotificationsView(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
