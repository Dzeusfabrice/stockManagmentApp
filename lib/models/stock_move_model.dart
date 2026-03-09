class StockMoveModel {
  final int id;
  final int? productId; // Optionnel : /stock/history ne retourne pas product_id
  final String type; // "IN" ou "OUT"
  final int quantity;
  final DateTime createdAt;
  final String? note;
  final String? productName;

  StockMoveModel({
    required this.id,
    this.productId,
    required this.type,
    required this.quantity,
    required this.createdAt,
    this.note,
    this.productName,
  });

  factory StockMoveModel.fromJson(Map<String, dynamic> json) {
    // L'API peut renvoyer "2026-02-15 15:14:13" (espace) ou "2026-02-15T15:14:13" (T)
    final rawDate = (json['created_at'] as String).replaceAll(' ', 'T');
    return StockMoveModel(
      id: json['id'] as int,
      productId: json['product_id'] as int?,
      type: json['type'] as String,
      quantity: json['quantity'] as int,
      createdAt: DateTime.parse(rawDate),
      note: json['note'] as String?,
      productName: json['product_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'type': type,
      'quantity': quantity,
      'created_at': createdAt.toIso8601String(),
      'note': note,
    };
  }
}
