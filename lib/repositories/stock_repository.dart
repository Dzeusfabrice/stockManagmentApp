import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import '../models/stock_move_model.dart';

class StockRepository {
  final ApiClient _apiClient = ApiClient();

  // ...existing code...
  /// Récupère l'état du stock
  Future<Map<String, dynamic>> getStockStatus() async {
    try {
      final response = await _apiClient.get(ApiConstants.stock);
      dynamic data;
      if (response.data is Map) {
        // Essayer 'stock' d'abord, puis 'data'
        if (response.data.containsKey('stock')) {
          data = response.data['stock'];
        } else if (response.data.containsKey('data')) {
          data = response.data['data'];
        } else {
          data = response.data;
        }
      } else {
        data = response.data;
      }
      return data as Map<String, dynamic>;
    } catch (e) {
      // Gérer le 405 / autres erreurs côté serveur sans faire planter l'UI
      print('⚠️ getStockStatus(): endpoint /stock non supporté ou erreur : $e');
      return <String, dynamic>{};
    }
  }

  /// Récupère l'historique des mouvements de stock
  Future<List<StockMoveModel>> getStockHistory() async {
    final response = await _apiClient.get(ApiConstants.stockHistory);
    final data =
        response.data is Map
            ? response.data['history'] as List
            : response.data as List;
    return data
        .map((json) => StockMoveModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
  // ...existing code...

  /// Met à jour le stock
  Future<Map<String, dynamic>> updateStock({
    required int productId,
    required String type, // 'IN' ou 'OUT'
    required int quantity,
    String? note,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.stock,
      data: {
        'product_id': productId,
        'type': type,
        'quantity': quantity,
        'note': note ?? 'RAS',
      },
    );

    dynamic data;
    if (response.data is Map) {
      // Essayer 'stock' d'abord, puis 'data'
      if (response.data.containsKey('stock')) {
        data = response.data['stock'];
      } else if (response.data.containsKey('data')) {
        data = response.data['data'];
      } else {
        data = response.data;
      }
    } else {
      data = response.data;
    }

    if (data is Map) {
      return data as Map<String, dynamic>;
    } else if (data is List) {
      // Si c'est une liste, retourner un map vide ou la première entrée
      return <String, dynamic>{};
    } else {
      return <String, dynamic>{};
    }
  }
}
