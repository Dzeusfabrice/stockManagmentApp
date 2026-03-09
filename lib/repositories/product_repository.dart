import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import '../models/product_model.dart';

class ProductRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<ProductModel>> getAllProducts() async {
    final response = await _apiClient.get(ApiConstants.products);
    final data = response.data is Map ? response.data['data'] as List : response.data as List;
    return data
        .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final response = await _apiClient.get(
      ApiConstants.products,
      queryParameters: {'q': query},
    );
    final data = response.data is Map ? response.data['data'] as List : response.data as List;
    return data
        .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<ProductModel> getProduct(int id) async {
    final response = await _apiClient.get(ApiConstants.productById(id));
    dynamic data;
    if (response.data is Map) {
      // Essayer 'product' d'abord, puis 'data'
      if (response.data.containsKey('product')) {
        data = response.data['product'];
      } else if (response.data.containsKey('data')) {
        data = response.data['data'];
      } else {
        data = response.data;
      }
    } else {
      data = response.data;
    }
    return ProductModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ProductModel> createProduct(ProductModel product) async {
    final response = await _apiClient.post(
      ApiConstants.products,
      data: {
        'name': product.name,
        'model': product.model,
        'category_id': product.categoryId,
        'price': product.price,
        'quantity_in_stock': product.quantityInStock,
        'status': product.status,
      },
    );
    dynamic data;
    if (response.data is Map) {
      // Essayer 'product' d'abord, puis 'data'
      if (response.data.containsKey('product')) {
        data = response.data['product'];
      } else if (response.data.containsKey('data')) {
        data = response.data['data'];
      } else {
        data = response.data;
      }
    } else {
      data = response.data;
    }
    return ProductModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ProductModel> updateProduct(ProductModel product) async {
    final response = await _apiClient.put(
      ApiConstants.productById(product.id),
      data: {
        'name': product.name,
        'model': product.model,
        'category_id': product.categoryId,
        'price': product.price,
        'quantity_in_stock': product.quantityInStock,
        'status': product.status,
      },
    );
    dynamic data;
    if (response.data is Map) {
      // Essayer 'product' d'abord, puis 'data'
      if (response.data.containsKey('product')) {
        data = response.data['product'];
      } else if (response.data.containsKey('data')) {
        data = response.data['data'];
      } else {
        data = response.data;
      }
    } else {
      data = response.data;
    }
    return ProductModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteProduct(int id) async {
    await _apiClient.delete(ApiConstants.productById(id));
  }
}
