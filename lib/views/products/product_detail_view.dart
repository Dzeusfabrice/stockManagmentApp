import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/product_controller.dart';
import '../../models/product_model.dart';
import '../../config/routes.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/common/custom_card.dart';
import '../../widgets/common/custom_button.dart';
import '../../config/theme.dart';
import '../../core/utils/toast_helper.dart';

class ProductDetailView extends StatelessWidget {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final product = Get.arguments as ProductModel;
    final productController = Get.find<ProductController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Détails du produit',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            tooltip: 'Modifier',
            onPressed: () => Get.toNamed(
              AppRoutes.productForm,
              arguments: product,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Supprimer',
            color: Colors.redAccent,
            onPressed: () => _showDeleteDialog(
              context,
              productController,
              product,
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// HEADER
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Modèle : ${product.model}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: Theme.of(context).hintColor),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// INFORMATIONS
            CustomCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _infoRow(
                    context,
                    icon: Icons.attach_money_rounded,
                    label: 'Prix',
                    value: Formatters.formatPrice(product.price),
                    color: Colors.green,
                  ),
                  const Divider(height: 28),
                  _infoRow(
                    context,
                    icon: Icons.inventory_2_rounded,
                    label: 'Quantité en stock',
                    value: '${product.quantityInStock}',
                    color: product.quantityInStock == 0
                        ? Colors.redAccent
                        : Colors.green,
                  ),
                  const Divider(height: 28),
                  _infoRow(
                    context,
                    icon: Icons.info_outline_rounded,
                    label: 'Statut',
                    value: product.status,
                  ),
                  const Divider(height: 28),
                  _infoRow(
                    context,
                    icon: Icons.calendar_today_rounded,
                    label: 'Date de création',
                    value: Formatters.formatDate(
                      product.createdAt,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            /// ACTION BUTTON
            CustomButton(
              text: 'Modifier le produit',
              icon: Icons.edit_rounded,
              onPressed: () => Get.toNamed(
                AppRoutes.productForm,
                arguments: product,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    Color? color,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: (color ??
                    Theme.of(context).colorScheme.primary)
                .withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color:
                color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Theme.of(context).hintColor),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    ProductController controller,
    ProductModel product,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Supprimer le produit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Voulez-vous vraiment supprimer le produit "${product.name}" ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Get.back();
              final success =
                  await controller.deleteProduct(product.id);
              if (success && context.mounted) {
                Get.back();
                ToastHelper.showSuccess('Produit supprimé avec succès');
              }
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}