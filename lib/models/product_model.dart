class ProductModel {
  final int id;
  final String name;
  final String model;
  final int categoryId;
  final double price;
  final int quantityInStock;
  final DateTime createdAt;
  final String status; // "en vente", "épuisé", "archivé"

  ProductModel({
    required this.id,
    required this.name,
    required this.model,
    required this.categoryId,
    required this.price,
    required this.quantityInStock,
    required this.createdAt,
    required this.status,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      name: json['name'] as String,
      model: json['model'] as String,
      categoryId: json['category_id'] as int,
      price: (json['price'] as num).toDouble(),
      quantityInStock: json['quantity_in_stock'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'model': model,
      'category_id': categoryId,
      'price': price,
      'quantity_in_stock': quantityInStock,
      'created_at': createdAt.toIso8601String(),
      'status': status,
    };
  }

  ProductModel copyWith({
    int? id,
    String? name,
    String? model,
    int? categoryId,
    double? price,
    int? quantityInStock,
    DateTime? createdAt,
    String? status,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      model: model ?? this.model,
      categoryId: categoryId ?? this.categoryId,
      price: price ?? this.price,
      quantityInStock: quantityInStock ?? this.quantityInStock,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }
}
