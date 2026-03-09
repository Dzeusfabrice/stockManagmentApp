import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../controllers/stock_controller.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/sales_controller.dart';
import '../../controllers/dashboard_controller.dart'; // Needed for refresh
import '../../core/utils/validators.dart';
import '../../core/utils/toast_helper.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_dropdown.dart';
import '../../config/theme.dart';
import 'package:collection/collection.dart';

class StockOutView extends StatefulWidget {
  const StockOutView({super.key});

  @override
  State<StockOutView> createState() => _StockOutViewState();
}

class _StockOutViewState extends State<StockOutView> {
  final _formKey = GlobalKey<FormState>();

  final StockController _stockController = Get.put(StockController());
  final ProductController _productController = Get.put(
    ProductController(),
    permanent: false,
  );
  final SalesController _salesController = Get.put(
    SalesController(),
  ); // Inject SalesController

  // 0: Selection, 1: Details
  int _step = 0;
  int? _selectedProductId;
  int _availableStock = 0;

  final TextEditingController _searchController = TextEditingController();
  final RxString _searchQuery = ''.obs;

  @override
  void initState() {
    super.initState();
    _stockController.clearForm();
    if (_productController.products.isEmpty) {
      _productController.loadProducts();
    }
  }

  void _onProductSelected(int id, int stock) {
    setState(() {
      _selectedProductId = id;
      _availableStock = stock;
      _step = 1;
    });
  }

  void _onBack() {
    if (_step == 1) {
      setState(() {
        _step = 0;
        _selectedProductId = null;
        _availableStock = 0;
      });
      _stockController.clearForm();
    } else {
      Get.back();
    }
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedProductId == null) {
        ToastHelper.showWarning('Veuillez sélectionner un produit');
        return;
      }

      final quantity = int.parse(_stockController.quantityController.text);

      // Stock check again just in case
      if (quantity > _availableStock) {
        ToastHelper.showError('Stock insuffisant');
        return;
      }

      final product = _productController.products.firstWhereOrNull(
        (p) => p.id == _selectedProductId,
      );
      if (product == null) return;

      // Use SalesController to create a sale (ensures sales history and stats are updated)
      final success = await _salesController.createSale(
        productId: _selectedProductId!,
        quantity: quantity,
        unitPrice: product.price, // Use product price
      );

      if (success) {
        // Also call POST /stock with type OUT to ensure the stock quantity is decremented
        await _stockController.updateStock(
          productId: _selectedProductId!,
          type: 'OUT',
          quantity: quantity,
          note:
              _stockController.noteController.text.trim().isEmpty
                  ? null
                  : _stockController.noteController.text.trim(),
        );

        // Refresh products to reflect new stock quantity
        if (Get.isRegistered<ProductController>()) {
          await Get.find<ProductController>().loadProducts();
        }
        // Refresh dashboard
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().loadDashboardData();
        }

        if (mounted) {
          setState(() {
            _step = 0;
            _selectedProductId = null;
          });
          _searchController.clear();
          _searchQuery.value = '';
          _stockController.clearForm();
          ToastHelper.showSuccess('Vente enregistrée avec succès');
        }
      } else if (mounted && _salesController.error.value.isNotEmpty) {
        ToastHelper.showError(_salesController.error.value);
      }
    }
  }

  String? _validateQuantity(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer une quantité';
    }
    final quantity = int.tryParse(value);
    if (quantity == null || quantity <= 0) {
      return 'Quantité invalide';
    }
    if (quantity > _availableStock) {
      return 'Stock insuffisant ($_availableStock disponible)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_step == 1) {
          _onBack();
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            _step == 0 ? 'Sortie de stock' : 'Détails de la sortie',
            style: TextStyle(fontSize: 20.sp),
          ),
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, size: 24.sp),
            onPressed: _onBack,
          ),
        ),
        body: SafeArea(
          child: _step == 0 ? _buildProductSelection() : _buildExitForm(),
        ),
      ),
    );
  }

  Widget _buildProductSelection() {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: EdgeInsets.all(20.w),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => _searchQuery.value = val,
            style: TextStyle(fontSize: 16.sp),
            decoration: InputDecoration(
              hintText: 'Rechercher un produit...',
              prefixIcon: Icon(Icons.search, size: 20.sp),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // Product List
        Expanded(
          child: Obx(() {
            if (_productController.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            final products =
                _productController.products.where((p) {
                  final query = _searchQuery.value.toLowerCase();
                  return p.name.toLowerCase().contains(query) ||
                      (p.model?.toLowerCase().contains(query) ?? false);
                }).toList();

            if (products.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 48.sp,
                      color: Theme.of(context).hintColor,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Aucun produit trouvé',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).hintColor,
                        fontSize: 16.sp,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              itemCount: products.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final product = products[index];
                final isOutOfStock = product.quantityInStock <= 0;

                return InkWell(
                  onTap:
                      isOutOfStock
                          ? null
                          : () => _onProductSelected(
                            product.id!,
                            product.quantityInStock,
                          ),
                  borderRadius: BorderRadius.circular(16.r),
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color:
                            isOutOfStock
                                ? Theme.of(
                                  context,
                                ).colorScheme.error.withOpacity(0.3)
                                : Theme.of(
                                  context,
                                ).dividerColor.withOpacity(0.5),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color:
                                isOutOfStock
                                    ? Theme.of(
                                      context,
                                    ).colorScheme.error.withOpacity(0.1)
                                    : Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            isOutOfStock
                                ? Icons.production_quantity_limits
                                : Icons.remove_circle_outline,
                            color:
                                isOutOfStock
                                    ? Theme.of(context).colorScheme.error
                                    : Colors.orange,
                            size: 24.sp,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      isOutOfStock
                                          ? Theme.of(context).hintColor
                                          : null,
                                  fontSize: 16.sp,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Modèle: ${product.model ?? "-"}',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).hintColor,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Dispo.',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).hintColor,
                                fontSize: 11.sp,
                              ),
                            ),
                            Text(
                              '${product.quantityInStock}',
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color:
                                    isOutOfStock
                                        ? Theme.of(context).colorScheme.error
                                        : Colors.orange,
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.chevron_right,
                          color:
                              isOutOfStock
                                  ? Theme.of(context).disabledColor
                                  : Colors.grey,
                          size: 20.sp,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildExitForm() {
    final selectedProduct = _productController.products.firstWhereOrNull(
      (p) => p.id == _selectedProductId,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (selectedProduct != null)
              Container(
                padding: EdgeInsets.all(16.w),
                margin: EdgeInsets.only(bottom: 24.h),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange, size: 24.sp),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Produit sélectionné',
                            style: TextStyle(
                              color: Colors.orange.withOpacity(0.8),
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            selectedProduct.name,
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                            ),
                          ),
                          Text(
                            'Stock disponible: ${selectedProduct.quantityInStock}',
                            style: TextStyle(
                              color: Colors.orange.withOpacity(0.8),
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            CustomTextField(
              label: 'Quantité à retirer',
              controller: _stockController.quantityController,
              validator: _validateQuantity,
              keyboardType: TextInputType.number,
              prefixIcon: Icons.remove_circle,
              hint: 'Ex: 5',
            ),
            SizedBox(height: 20.h),

            CustomTextField(
              label: 'Note (optionnel)',
              controller: _stockController.noteController,
              maxLines: 4,
              prefixIcon: Icons.note_outlined,
              hint: 'Motif de la sortie...',
            ),
            SizedBox(height: 32.h),

            Obx(
              () => CustomButton(
                text: 'Confirmer la sortie',
                onPressed: _handleSubmit,
                isLoading: _stockController.isLoading.value,
                icon: Icons.output_rounded,
                backgroundColor: Colors.orange, // Orange pour sortie
              ),
            ),
          ],
        ),
      ),
    );
  }
}
