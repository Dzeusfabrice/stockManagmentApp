import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../repositories/category_repository.dart';
import '../models/category_model.dart';
import '../core/errors/error_handler.dart';

class CategoryController extends GetxController {
  final CategoryRepository _repository = CategoryRepository();

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  
  // Form Controllers
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  
  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    descriptionController = TextEditingController();
    loadCategories();
    print('Categories loaded: ${categories.value}');
  }

  void clearForm() {
    nameController.clear();
    descriptionController.clear();
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  Future<void> loadCategories() async {
    try {
      isLoading.value = true;
      error.value = '';
      final result = await _repository.getAllCategories();
      categories.value = result;
      print('Categories loaded: ${categories.value}');
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      // error.value = ErrorHandler.getErrorMessage(e);
    }
  }

  Future<bool> createCategory(CategoryModel category) async {
    try {
      isLoading.value = true;
      error.value = '';
      final created = await _repository.createCategory(category);
      categories.add(created);
      clearForm();
      isLoading.value = false;
      Get.back();
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      print('Error creating category: ${error.value}');
      return false;
    }
  }

  Future<bool> updateCategory(CategoryModel category) async {
    try {
      isLoading.value = true;
      error.value = '';
      final updated = await _repository.updateCategory(category);
      final index = categories.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        categories[index] = updated;
      }
      clearForm();
      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      isLoading.value = true;
      error.value = '';
      await _repository.deleteCategory(id);
      categories.removeWhere((c) => c.id == id);
      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = ErrorHandler.getErrorMessage(e);
      return false;
    }
  }
}
