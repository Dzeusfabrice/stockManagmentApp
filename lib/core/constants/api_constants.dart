class ApiConstants {
  static const String baseUrl =
      'https://basilo-store-api.basilo-store-api.workers.dev';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // Categories endpoints
  static const String categories = '/categories';
  static String categoryById(int id) => '/categories/$id';

  // Products endpoints
  static const String products = '/products';
  static String productById(int id) => '/products/$id';

  // Stock endpoints
  static const String stock = '/stock';
  static const String stockHistory = '/stock/history';

  // Sales endpoints
  static const String sales = '/sales';
  static String saleById(int id) => '/sales/$id';
  static String saleInvoice(int id) => '/sales/$id/invoice';
}
