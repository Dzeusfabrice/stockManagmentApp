class DashboardMock {
  static const double dailyRevenue = 125000;
  static const int dailySales = 18;
  static const int outOfStockProducts = 3;

  static const List<Map<String, dynamic>> topProducts = [
    {
      'name': 'Casque Bluetooth',
      'quantity': 12,
      'price': 35000,
    },
    {
      'name': 'Souris Gaming',
      'quantity': 8,
      'price': 15000,
    },
    {
      'name': 'Clavier Mécanique',
      'quantity': 5,
      'price': 45000,
    },
  ];

  static const List<double> weeklySales = [
    30000,
    45000,
    60000,
    52000,
    70000,
    90000,
    125000,
  ];
}
