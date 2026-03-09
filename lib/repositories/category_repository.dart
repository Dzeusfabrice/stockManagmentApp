import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<CategoryModel>> getAllCategories() async {
    final response = await _apiClient.get(ApiConstants.categories);
    final data = response.data is Map ? response.data['data'] as List : response.data as List;
    return data
        .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<CategoryModel> createCategory(CategoryModel category) async {
    final response = await _apiClient.post(
      ApiConstants.categories,
      data: {
        'name': category.name,
        'description': category.description,
      },
    );
    dynamic data;
    if (response.data is Map) {
      // Essayer 'category' d'abord, puis 'data'
      if (response.data.containsKey('category')) {
        data = response.data['category'];
      } else if (response.data.containsKey('data')) {
        data = response.data['data'];
      } else {
        data = response.data;
      }
    } else {
      data = response.data;
    }
    return CategoryModel.fromJson(data as Map<String, dynamic>);
  }

  Future<CategoryModel> updateCategory(CategoryModel category) async {
    final response = await _apiClient.put(
      ApiConstants.categoryById(category.id),
      data: {
        'name': category.name,
        'description': category.description,
      },
    );
    dynamic data;
    if (response.data is Map) {
      // Essayer 'category' d'abord, puis 'data'
      if (response.data.containsKey('category')) {
        data = response.data['category'];
      } else if (response.data.containsKey('data')) {
        data = response.data['data'];
      } else {
        data = response.data;
      }
    } else {
      data = response.data;
    }
    return CategoryModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteCategory(int id) async {
    await _apiClient.delete(ApiConstants.categoryById(id));
  }
}
