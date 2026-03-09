class SalesStatsModel {
  final int totalSales;
  final double totalRevenue;
  final List<ProductSalesStat> topProducts;

  SalesStatsModel({
    required this.totalSales,
    required this.totalRevenue,
    required this.topProducts,
  });

  factory SalesStatsModel.fromJson(Map<String, dynamic> json) {
    return SalesStatsModel(
      totalSales: json['total_sales'] as int? ?? 0,
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
      topProducts: (json['top_products'] as List<dynamic>?)
              ?.map((e) => ProductSalesStat.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class ProductSalesStat {
  final int productId;
  final String productName;
  final int quantitySold;
  final double totalRevenue;

  ProductSalesStat({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.totalRevenue,
  });

  factory ProductSalesStat.fromJson(Map<String, dynamic> json) {
    return ProductSalesStat(
      productId: json['product_id'] as int,
      productName: json['product_name'] as String,
      quantitySold: json['quantity_sold'] as int,
      totalRevenue: (json['total_revenue'] as num).toDouble(),
    );
  }
}
