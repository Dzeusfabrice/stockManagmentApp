import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/sales_controller.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart' as app_error;
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/custom_card.dart';
import '../../widgets/common/invoice_download_dialog.dart';
import '../../config/theme.dart';
import '../../core/utils/toast_helper.dart';

class SalesHistoryView extends StatelessWidget {
  const SalesHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SalesController());

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Historique des ventes'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadSales,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.sales.isEmpty) {
          return const LoadingWidget();
        }

        if (controller.error.value.isNotEmpty && controller.sales.isEmpty) {
          return app_error.AppErrorWidget(
            message: controller.error.value,
            onRetry: controller.loadSales,
          );
        }

        if (controller.sales.isEmpty) {
          return EmptyStateWidget(
            message: 'Aucune vente enregistrée',
            icon: Icons.shopping_cart_outlined,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadSales,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.sales.length,
            itemBuilder: (context, index) {
              final sale = controller.sales[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: (Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? const Color(0xFF818CF8)
                                            : Theme.of(context).primaryColor)
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.shopping_bag,
                                    color:
                                        Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? const Color(0xFF818CF8)
                                            : Theme.of(context).primaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    sale.productName ?? 'Produit inconnu',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: (Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xFF818CF8)
                                      : Theme.of(context).primaryColor)
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              Formatters.formatPrice(sale.totalPrice),
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(
                                color:
                                    Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? const Color(0xFF818CF8)
                                        : Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withOpacity(0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            _buildInfoItem(
                              context,
                              Icons.inventory_2,
                              'Quantité',
                              '${sale.quantity}',
                            ),
                            const SizedBox(width: 24),
                            _buildInfoItem(
                              context,
                              Icons.attach_money,
                              'Prix unitaire',
                              Formatters.formatPrice(sale.unitPrice),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: Theme.of(context).hintColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            Formatters.formatDateTime(sale.createdAt),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Theme.of(context).hintColor),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(
                              Icons.download_rounded,
                              color:
                                  Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xFF818CF8)
                                      : Theme.of(context).primaryColor,
                            ),
                            onPressed: () async {
                              final fileName = controller.getInvoiceFileName(
                                sale.id,
                              );
                              InvoiceDownloadDialog.show(
                                context: context,
                                downloadFuture: controller
                                    .downloadAndSaveInvoice(sale.id),
                                invoiceFileName: fileName,
                                onComplete: () {
                                  ToastHelper.showSuccess(
                                    'Facture téléchargée avec succès\n dans le Dossier: Basilo Store',
                                  );
                                },
                                onError: () {
                                  ToastHelper.showError(
                                    'Erreur lors du téléchargement',
                                  );
                                },
                              );
                            },
                            tooltip: 'Télécharger la facture',
                            iconSize: 22,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Theme.of(context).hintColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
