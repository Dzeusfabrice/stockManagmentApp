import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/stock_controller.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart' as app_error;
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/stock/stock_move_item.dart';

class StockHistoryView extends StatelessWidget {
  const StockHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StockController());

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Historique du stock'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadStockHistory,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche et filtres
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) => controller.searchQuery.value = value,
                  decoration: InputDecoration(
                    hintText: 'Rechercher un produit...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Row(
                    children: [
                      _buildFilterChip(context, controller, 'Tout', 'ALL'),
                      const SizedBox(width: 8),
                      _buildFilterChip(context, controller, 'Entrées', 'IN'),
                      const SizedBox(width: 8),
                      _buildFilterChip(context, controller, 'Sorties', 'OUT'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.stockHistory.isEmpty) {
                return const LoadingWidget();
              }

              if (controller.error.value.isNotEmpty &&
                  controller.stockHistory.isEmpty) {
                return app_error.AppErrorWidget(
                  message: controller.error.value,
                  onRetry: controller.loadStockHistory,
                );
              }

              final filteredData = controller.filteredStockHistory;

              if (filteredData.isEmpty) {
                return EmptyStateWidget(
                  message:
                      controller.searchQuery.value.isEmpty &&
                              controller.selectedType.value == 'ALL'
                          ? 'Aucun historique de stock disponible'
                          : 'Aucun résultat pour cette recherche',
                  icon: Icons.history,
                );
              }

              return RefreshIndicator(
                onRefresh: controller.loadStockHistory,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredData.length,
                  itemBuilder: (context, index) {
                    final move = filteredData[index];
                    return StockMoveItem(move: move);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    StockController controller,
    String label,
    String type,
  ) {
    final isSelected = controller.selectedType.value == type;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: ChoiceChip(
        label: Center(
          child: Text(
            label,
            style: TextStyle(
              color:
                  isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : Colors.black87),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            controller.selectedType.value = type;
          }
        },
        selectedColor: Theme.of(context).primaryColor,
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.grey[200],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          // borderSide: BorderSide.none,
        ),
        showCheckmark: false,
      ),
    );
  }
}
