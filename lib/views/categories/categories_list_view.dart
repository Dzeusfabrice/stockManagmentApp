import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controllers/category_controller.dart';
import '../../config/routes.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart' as app_error;
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/custom_card.dart';
import '../../config/theme.dart';
import '../../core/utils/toast_helper.dart';

class CategoriesListView extends StatelessWidget {
  const CategoriesListView({super.key});

  @override
  Widget build(BuildContext context) {
    final CategoryController controller = Get.put(CategoryController());

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'Catégories',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20.sp),
        ),
      ),

      body: Obx(() {
        /// LOADING
        if (controller.isLoading.value && controller.categories.isEmpty) {
          return const LoadingWidget();
        }

        /// ERROR
        if (controller.error.value.isNotEmpty &&
            controller.categories.isEmpty) {
          return app_error.AppErrorWidget(
            message: controller.error.value,
            onRetry: controller.loadCategories,
          );
        }

        /// EMPTY
        if (controller.categories.isEmpty) {
          return EmptyStateWidget(
            message: 'Aucune catégorie enregistrée',
            icon: Icons.category_outlined,
            action: ElevatedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.categoryForm),
              icon: Icon(Icons.add, size: 20.sp),
              label: Text(
                'Créer une catégorie',
                style: TextStyle(fontSize: 14.sp),
              ),
            ),
          );
        }

        /// LIST
        return RefreshIndicator(
          onRefresh: controller.loadCategories,
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
            itemCount: controller.categories.length,
            separatorBuilder: (_, __) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final category = controller.categories[index];

              return CustomCard(
                padding: EdgeInsets.all(16.w),
                onTap:
                    () => Get.toNamed(
                      AppRoutes.categoryForm,
                      arguments: category,
                    ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    /// ICON BADGE
                    Container(
                      width: 44.w,
                      height: 44.h,
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.category_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 24.sp,
                      ),
                    ),

                    SizedBox(width: 16.w),

                    /// TEXT
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.name,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16.sp,
                            ),
                          ),
                          if (category.description != null &&
                              category.description!.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 4.h),
                              child: Text(
                                category.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).hintColor,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    /// DELETE
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.redAccent,
                        size: 24.sp,
                      ),
                      tooltip: 'Supprimer',
                      onPressed:
                          () =>
                              _showDeleteDialog(context, controller, category),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.categoryForm),
        icon: Icon(Icons.add_rounded, size: 24.sp),
        label: Text(
          'Nouvelle Catégorie',
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    CategoryController controller,
    category,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          'Supprimer la catégorie',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18.sp),
        ),
        content: Text(
          'Voulez-vous vraiment supprimer la catégorie "${category.name}" ?',
          style: TextStyle(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Annuler', style: TextStyle(fontSize: 14.sp)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            onPressed: () async {
              Get.back();
              final success = await controller.deleteCategory(category.id);
              if (success && context.mounted) {
                ToastHelper.showSuccess('Catégorie supprimée avec succès');
              }
            },
            child: Text(
              'Supprimer',
              style: TextStyle(fontSize: 14.sp, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
