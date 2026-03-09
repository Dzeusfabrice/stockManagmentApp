import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/category_controller.dart';
import '../../models/product_model.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/toast_helper.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_dropdown.dart';

class ProductFormView extends StatefulWidget {
  const ProductFormView({super.key});

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final _formKey = GlobalKey<FormState>();
  
  final ProductController _productController = Get.find<ProductController>();
  final CategoryController _categoryController = Get.find<CategoryController>();
  
  int? _selectedCategoryId;
  String _selectedStatus = 'en vente';
  
  late final ProductModel? _product;

  final List<String> _statusOptions = ['en vente', 'épuisé', 'archivé'];

  @override
  void initState() {
    super.initState();
    _product = Get.arguments as ProductModel?;
    if (_product != null) {
      _productController.nameController.text = _product!.name;
      _productController.modelController.text = _product!.model;
      _productController.priceController.text = _product!.price.toString();
      _productController.quantityController.text = _product!.quantityInStock.toString();
      _selectedCategoryId = _product!.categoryId;
      _selectedStatus = _product!.status;
    } else {
      _productController.clearForm();
    }
    
    // Charger les catégories si nécessaire
    if (_categoryController.categories.isEmpty) {
      _categoryController.loadCategories();
    }
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategoryId == null) {
        ToastHelper.showWarning('Veuillez sélectionner une catégorie');
        return;
      }

      final product = ProductModel(
        id: _product?.id ?? 0,
        name: _productController.nameController.text.trim(),
        model: _productController.modelController.text.trim(),
        categoryId: _selectedCategoryId!,
        price: double.parse(_productController.priceController.text),
        quantityInStock: int.parse(_productController.quantityController.text),
        createdAt: _product?.createdAt ?? DateTime.now(),
        status: _selectedStatus,
      );

      final success = _product == null
          ? await _productController.createProduct(product)
          : await _productController.updateProduct(product);

      if (success && mounted) {
        Get.back();
        final message = _product == null
            ? 'Produit créé avec succès'
            : 'Produit modifié avec succès';
        ToastHelper.showSuccess(message);
      } else if (mounted && _productController.error.value.isNotEmpty) {
        ToastHelper.showError(_productController.error.value);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_product == null ? 'Nouveau produit' : 'Modifier le produit'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                label: 'Nom du produit',
                controller: _productController.nameController,
                validator: (value) => Validators.required(value, fieldName: 'Le nom'),
                prefixIcon: Icons.shopping_bag,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Modèle',
                controller: _productController.modelController,
                validator: (value) => Validators.required(value, fieldName: 'Le modèle'),
                prefixIcon: Icons.label,
              ),
              const SizedBox(height: 16),
              Obx(
                () => CustomDropdown<int?>(
                  label: 'Catégorie',
                  value: _selectedCategoryId,
                  items: _categoryController.categories.map(
                    (category) => DropdownMenuItem<int?>(
                      value: category.id,
                      child: Text(category.name),
                    ),
                  ).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
                  validator: (value) => value == null
                      ? 'Veuillez sélectionner une catégorie'
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Prix',
                controller: _productController.priceController,
                validator: Validators.price,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.attach_money,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Quantité en stock',
                controller: _productController.quantityController,
                validator: Validators.positiveInteger,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.inventory_2,
              ),
              const SizedBox(height: 16),
              CustomDropdown<String>(
                label: 'Statut',
                value: _selectedStatus,
                items: _statusOptions.map(
                  (status) => DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  ),
                ).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                },
              ),
              const SizedBox(height: 32),
              Obx(
                () => CustomButton(
                  text: _product == null ? 'Créer' : 'Modifier',
                  onPressed: _handleSubmit,
                  isLoading: _productController.isLoading.value,
                  icon: _product == null ? Icons.add : Icons.save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
