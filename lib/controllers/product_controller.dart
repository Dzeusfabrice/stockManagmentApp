import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../repositories/product_repository.dart';
import '../models/product_model.dart';
import '../core/errors/error_handler.dart';

class ProductController extends GetxController {
  final ProductRepository _repository = ProductRepository();

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<ProductModel> filteredProducts = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString searchQuery = ''.obs;
  final Rxn<int> selectedCategoryId = Rxn<int>();
  
  // Form Controllers
  late final TextEditingController nameController;
  late final TextEditingController modelController;
  late final TextEditingController priceController;
  late final TextEditingController quantityController;

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    modelController = TextEditingController();
    priceController = TextEditingController();
    quantityController = TextEditingController();
    loadProducts();
    ever(searchQuery, (_) => _applyFilters());
    ever(selectedCategoryId, (_) => _applyFilters());
  }

  void clearForm() {
    nameController.clear();
    modelController.clear();
    priceController.clear();
    quantityController.clear();
  }

  @override
  void onClose() {
    nameController.dispose();
    modelController.dispose();
    priceController.dispose();
    quantityController.dispose();
    super.onClose();
  }

  void resetForm(produit) {
    searchQuery.value = '';
    selectedCategoryId.value = null;
    produit.name = '';
    produit.model = '';   
    produit.categoryId = 0;
    produit.price = 0.0;
    produit.quantityInStock = 0;
    produit.status = 'active';
  }
  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      error.value = '';
      final result = await _repository.getAllProducts();
      products.value = result;
      _applyFilters();
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
    }
  }

  Future<void> searchProducts(String query) async {
    try {
      isLoading.value = true;
      error.value = '';
      if (query.isEmpty) {
        await loadProducts();
        return;
      }
      final result = await _repository.searchProducts(query);
      products.value = result;
      _applyFilters();
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
    }
  }

  void _applyFilters() {
    var filtered = products.toList();

    // Filtre par recherche
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      filtered = filtered.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.model.toLowerCase().contains(query);
      }).toList();
    }

    // Filtre par catégorie
    if (selectedCategoryId.value != null) {
      filtered = filtered
          .where((product) => product.categoryId == selectedCategoryId.value)
          .toList();
    }

    filteredProducts.value = filtered;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void setSelectedCategory(int? categoryId) {
    selectedCategoryId.value = categoryId;
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedCategoryId.value = null;
  }

  Future<ProductModel?> getProduct(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      final product = await _repository.getProduct(id);
      isLoading.value = false;
      return product;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      return null;
    }
  }

  Future<bool> createProduct(ProductModel product) async {
    try {
      isLoading.value = true;
      error.value = '';
      final created = await _repository.createProduct(product);
      products.add(created);
      clearForm();
      _applyFilters();
      isLoading.value = false;
      Get.back();
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      print('Error creating product,,,,,,,,,,,,,,,,,,,,: $error.value');
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      isLoading.value = true;
      error.value = '';
      final updated = await _repository.updateProduct(product);
      final index = products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        products[index] = updated;
      }
      _applyFilters();
      clearForm();
      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      await _repository.deleteProduct(id);
      products.removeWhere((p) => p.id == id);
      _applyFilters();
      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      return false;
    }
  }
 
}
