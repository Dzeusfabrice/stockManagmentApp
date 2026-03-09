import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../controllers/stock_controller.dart';
import '../../controllers/product_controller.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/toast_helper.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_dropdown.dart';
import '../../config/theme.dart';
import 'package:collection/collection.dart';

class StockInView extends StatefulWidget {
  const StockInView({super.key});

  @override
  State<StockInView> createState() => _StockInViewState();
}

class _StockInViewState extends State<StockInView> {
  final _formKey = GlobalKey<FormState>();
  
  final StockController _stockController = Get.put(StockController());
  final ProductController _productController = Get.put(ProductController(), permanent: false);
  
  // 0: Selection, 1: Details
  int _step = 0;
  int? _selectedProductId;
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

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedProductId == null) {
        ToastHelper.showWarning('Veuillez sélectionner un produit');
        return;
      }

      final success = await _stockController.updateStock(
        productId: _selectedProductId!,
        type: 'IN',
        quantity: int.parse(_stockController.quantityController.text),
        note: _stockController.noteController.text.trim().isEmpty
            ? null
            : _stockController.noteController.text.trim(),
      );

      if (success && mounted) {
        setState(() {
          _step = 0;
          _selectedProductId = null;
        });
        _searchController.clear();
        _searchQuery.value = '';
        ToastHelper.showSuccess('Stock mis à jour avec succès');
      } else if (mounted && _stockController.error.value.isNotEmpty) {
        ToastHelper.showError(_stockController.error.value);
      }
    }
  }

  void _onProductSelected(int id) {
    setState(() {
      _selectedProductId = id;
      _step = 1;
    });
  }

  void _onBack() {
    if (_step == 1) {
      setState(() {
        _step = 0;
        _selectedProductId = null;
      });
      _stockController.clearForm();
    } else {
      Get.back();
    }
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
            _step == 0 ? 'Entrée de stock' : 'Détails de l\'entrée',
            style: TextStyle(fontSize: 20.sp),
          ),
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, size: 24.sp),
            onPressed: _onBack,
          ),
        ),
        body: SafeArea(
          child: _step == 0 ? _buildProductSelection() : _buildEntryForm(),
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
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
            
            final products = _productController.products.where((p) {
              final query = _searchQuery.value.toLowerCase();
              return p.name.toLowerCase().contains(query) || 
                     (p.model?.toLowerCase().contains(query) ?? false);
            }).toList();

            if (products.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 48.sp, color: Theme.of(context).hintColor),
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
                return InkWell(
                  onTap: () => _onProductSelected(product.id!),
                  borderRadius: BorderRadius.circular(16.r),
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: Theme.of(context).dividerColor.withOpacity(0.5),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.inventory_2,
                            color: AppTheme.primaryBlue,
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
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.sp,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Modèle: ${product.model ?? "-"}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
                              'Stock',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).hintColor,
                                fontSize: 11.sp,
                              ),
                            ),
                            Text(
                              '${product.quantityInStock}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryBlue,
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 8.w),
                        Icon(Icons.chevron_right, color: Colors.grey, size: 20.sp),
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

  Widget _buildEntryForm() {
     final selectedProduct = _productController.products.firstWhereOrNull((p) => p.id == _selectedProductId);
     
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
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Theme.of(context).primaryColor, size: 24.sp),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Produit sélectionné',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor.withOpacity(0.8),
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              selectedProduct.name,
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                              ),
                            ),
                            Text(
                              'Stock actuel: ${selectedProduct.quantityInStock}',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor.withOpacity(0.8),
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
                label: 'Quantité à ajouter',
                controller: _stockController.quantityController,
                validator: Validators.positiveInteger,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.add_circle_outline,
                hint: 'Ex: 10',
              ),
              SizedBox(height: 20.h),
              
              CustomTextField(
                label: 'Note (optionnel)',
                controller: _stockController.noteController,
                maxLines: 4,
                prefixIcon: Icons.note_outlined,
                hint: 'Motif de l\'entrée, fournisseur, etc.',
              ),
              SizedBox(height: 32.h),
              
              Obx(
                () => CustomButton(
                  text: 'Valider l\'entrée',
                  onPressed: _handleSubmit,
                  isLoading: _stockController.isLoading.value,
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
        ),
     );
  }
}
