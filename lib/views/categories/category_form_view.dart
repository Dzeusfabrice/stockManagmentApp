import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/category_controller.dart';
import '../../models/category_model.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/toast_helper.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class CategoryFormView extends StatefulWidget {
  const CategoryFormView({super.key});

  @override
  State<CategoryFormView> createState() => _CategoryFormViewState();
}

class _CategoryFormViewState extends State<CategoryFormView> {
  final _formKey = GlobalKey<FormState>();
  final CategoryController _controller = Get.find<CategoryController>();
  late final CategoryModel? _category;

  @override
  void initState() {
    super.initState();
    _category = Get.arguments as CategoryModel?;
    if (_category != null) {
      _controller.nameController.text = _category!.name;
      _controller.descriptionController.text = _category!.description ?? '';
    } else {
      _controller.clearForm();
    }
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final category = CategoryModel(
        id: _category?.id ?? 0,
        name: _controller.nameController.text.trim(),
        description: _controller.descriptionController.text.trim().isEmpty
            ? null
            : _controller.descriptionController.text.trim(),
      );

      final success = _category == null
          ? await _controller.createCategory(category)
          : await _controller.updateCategory(category);

      if (success && mounted) {
        Get.back();
        ToastHelper.showSuccess(
          _category == null
              ? 'Catégorie créée avec succès'
              : 'Catégorie modifiée avec succès',
        );
      } else if (mounted && _controller.error.value.isNotEmpty) {
        ToastHelper.showError(_controller.error.value);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_category == null ? 'Nouvelle catégorie' : 'Modifier la catégorie'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                label: 'Nom de la catégorie',
                controller: _controller.nameController,
                validator: (value) => Validators.required(value, fieldName: 'Le nom'),
                prefixIcon: Icons.category,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Description (optionnel)',
                controller: _controller.descriptionController,
                maxLines: 3,
                prefixIcon: Icons.description,
              ),
              const SizedBox(height: 32),
              Obx(
                () => CustomButton(
                  text: _category == null ? 'Créer' : 'Modifier',
                  onPressed: _handleSubmit,
                  isLoading: _controller.isLoading.value,
                  icon: _category == null ? Icons.add : Icons.save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
