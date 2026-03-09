import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controllers/product_controller.dart';
import '../../controllers/category_controller.dart';
import '../../config/routes.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart' as app_error;
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/products/product_card.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_dropdown.dart';

class ProductsListView extends StatelessWidget {
  const ProductsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.put(ProductController());
    final categoryController = Get.put(CategoryController());

    /// Charger les catégories si nécessaire
    if (categoryController.categories.isEmpty) {
      categoryController.loadCategories();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Produits',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20.sp),
        ),
        elevation: 0,
      ),

      body: Column(
        children: [
          /// FILTRES
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8.r,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: Column(
              children: [
                CustomTextField(
                  label: 'Rechercher un produit',
                  hint: 'Nom ou modèle',
                  prefixIcon: Icons.search_rounded,
                  onChanged: productController.setSearchQuery,
                ),
                SizedBox(height: 12.h),

                Obx(
                  () => CustomDropdown<int?>(
                    label: 'Filtrer par catégorie',
                    value: productController.selectedCategoryId.value,
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Toutes les catégories'),
                      ),
                      ...categoryController.categories.map(
                        (category) => DropdownMenuItem<int?>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      ),
                    ],
                    onChanged: productController.setSelectedCategory,
                  ),
                ),

                Obx(() {
                  final hasFilters =
                      productController.searchQuery.value.isNotEmpty ||
                      productController.selectedCategoryId.value != null;

                  if (!hasFilters) return const SizedBox();

                  return Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        icon: Icon(Icons.clear_rounded, size: 18.sp),
                        label: Text(
                          'Effacer les filtres',
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        onPressed: () {
                          productController.clearFilters();
                          productController.loadProducts();
                        },
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          /// LISTE PRODUITS
          Expanded(
            child: Obx(() {
              if (productController.isLoading.value &&
                  productController.filteredProducts.isEmpty) {
                return const LoadingWidget();
              }

              if (productController.error.value.isNotEmpty &&
                  productController.filteredProducts.isEmpty) {
                return app_error.AppErrorWidget(
                  message: productController.error.value,
                  onRetry: productController.loadProducts,
                );
              }

              if (productController.filteredProducts.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.inventory_2_outlined,
                  message: 'Aucun produit trouvé',
                  action: ElevatedButton.icon(
                    icon: Icon(Icons.add_rounded, size: 20.sp),
                    label: Text(
                      'Ajouter un produit',
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    onPressed: () => Get.toNamed(AppRoutes.productForm),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: productController.loadProducts,
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
                  itemCount: productController.filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = productController.filteredProducts[index];

                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: ProductCard(
                        product: product,
                        onTap:
                            () => Get.toNamed(
                              AppRoutes.productDetail,
                              arguments: product,
                            ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.productForm),
        icon: Icon(Icons.add_rounded, size: 24.sp),
        label: Text(
          'Nouveau Produit',
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }
}
