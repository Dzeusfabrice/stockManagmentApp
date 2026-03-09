import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/sales_controller.dart';
import '../../controllers/product_controller.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/toast_helper.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_dropdown.dart';
import '../../config/theme.dart';

class SaleFormView extends StatefulWidget {
  const SaleFormView({super.key});

  @override
  State<SaleFormView> createState() => _SaleFormViewState();
}

class _SaleFormViewState extends State<SaleFormView> {
  final _formKey = GlobalKey<FormState>();
  
  final SalesController _salesController = Get.put(SalesController());
  final ProductController _productController = Get.put(ProductController(), permanent: false);
  
  int? _selectedProductId;

  @override
  void initState() {
    super.initState();
    _salesController.clearForm();
    if (_productController.products.isEmpty) {
      _productController.loadProducts();
    }
  }

  void _updateProductPrice(int? productId) {
    if (productId != null) {
      final product = _productController.products.firstWhere(
        (p) => p.id == productId,
        orElse: () => _productController.products.first,
      );
      setState(() {
        _salesController.unitPriceController.text = product.price.toStringAsFixed(2);
      });
    } else {
      setState(() {
        _salesController.unitPriceController.clear();
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedProductId == null) {
        ToastHelper.showWarning('Veuillez sélectionner un produit');
        return;
      }

      final unitPrice = _salesController.unitPriceController.text.isNotEmpty
          ? double.tryParse(_salesController.unitPriceController.text)
          : null;

      final success = await _salesController.createSale(
        productId: _selectedProductId!,
        quantity: int.parse(_salesController.quantityController.text),
        unitPrice: unitPrice,
      );

      if (success && mounted) {
        _formKey.currentState!.reset();
        _selectedProductId = null;
        Get.back();
        ToastHelper.showSuccess('Vente créée avec succès');
      } else if (mounted && _salesController.error.value.isNotEmpty) {
        ToastHelper.showError(_salesController.error.value);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Nouvelle vente'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20).copyWith(bottom: 50),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header avec icône
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.shopping_cart,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Enregistrer une vente',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Créez une nouvelle vente pour un produit',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).hintColor,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // Sélection du produit
                Obx(
                  () => CustomDropdown<int?>(
                    label: 'Produit',
                    value: _selectedProductId,
                    items: _productController.products.map(
                      (product) => DropdownMenuItem<int?>(
                        value: product.id,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${product.model} • ${product.price.toStringAsFixed(2)} FCFA',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedProductId = value;
                      });
                      _updateProductPrice(value);
                    },
                    validator: (value) => value == null
                        ? 'Veuillez sélectionner un produit'
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                
                // Quantité
                CustomTextField(
                  label: 'Quantité',
                  controller: _salesController.quantityController,
                  validator: Validators.positiveInteger,
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.numbers,
                  hint: 'Entrez la quantité vendue',
                ),
                const SizedBox(height: 20),
                
                // Prix unitaire
                CustomTextField(
                  label: 'Prix unitaire (optionnel)',
                  controller: _salesController.unitPriceController,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Prix invalide';
                      }
                    }
                    return null;
                  },
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  prefixIcon: Icons.attach_money,
                  hint: 'Laissez vide pour utiliser le prix par défaut',
                ),
                const SizedBox(height: 32),
                
                // Bouton de soumission
                Obx(
                  () => CustomButton(
                    text: 'Créer la vente',
                    onPressed: _handleSubmit,
                    isLoading: _salesController.isLoading.value,
                    icon: Icons.add_shopping_cart,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
