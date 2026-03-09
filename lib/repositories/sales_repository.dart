import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import '../models/sale_model.dart';

class SalesRepository {
  final ApiClient _apiClient = ApiClient();

  /// Liste toutes les ventes
  Future<List<SaleModel>> getAllSales() async {
    final response = await _apiClient.get(ApiConstants.sales);
    final data = response.data is Map ? response.data['data'] as List : response.data as List;
    return data
        .map((json) => SaleModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Crée une nouvelle vente
  Future<SaleModel> createSale({
    required int productId,
    required int quantity,
    double? unitPrice,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.sales,
      data: {
        'product_id': productId,
        'quantity': quantity,
        if (unitPrice != null) 'unit_price': unitPrice,
      },
    );
    dynamic data;
    if (response.data is Map) {
      // Essayer 'sale' d'abord, puis 'data'
      if (response.data.containsKey('sale')) {
        data = response.data['sale'];
      } else if (response.data.containsKey('data')) {
        data = response.data['data'];
      } else {
        data = response.data;
      }
    } else {
      data = response.data;
    }
    return SaleModel.fromJson(data as Map<String, dynamic>);
  }

  /// Exporte la facture d'une vente
  Future<Uint8List> exportInvoice(int saleId) async {
    final response = await _apiClient.get(
      ApiConstants.saleInvoice(saleId),
      options: Options(responseType: ResponseType.bytes),
    );
    return response.data as Uint8List;
  }
}
