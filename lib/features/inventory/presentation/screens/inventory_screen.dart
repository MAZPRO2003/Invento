import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animations/animations.dart';
import 'package:invento/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';
import 'package:invento/features/inventory/domain/product.dart';
import 'package:invento/core/utils/export_helper.dart';
import 'add_edit_product_screen.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.fact_check),
            onPressed: () => context.push('/inventory/audit'),
            tooltip: 'Audit / Stock Take',
          ),
          IconButton(
            icon: const Icon(Icons.sensors),
            onPressed: () => context.push('/inventory/rfid'),
            tooltip: 'RFID Scan',
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => context.push('/inventory/ar'),
            tooltip: 'AR Search',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) async {
              if (value == 'export') {
                await ExportHelper.exportInventoryToCsv(inventory);
              } else if (value == 'import') {
                final imported = await ExportHelper.importInventoryFromCsv();
                if (imported != null && imported.isNotEmpty && context.mounted) {
                  final notifier = ref.read(inventoryProvider.notifier);
                  int count = 0;
                  for (var p in imported) {
                    try {
                      notifier.addProduct(p);
                      count++;
                    } catch (_) {
                      // Skip duplicates
                    }
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Imported $count new products successfully.')),
                  );
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'import',
                child: Row(
                  children: [Icon(Icons.file_download, size: 20), SizedBox(width: 8), Text('Import CSV')],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [Icon(Icons.file_upload, size: 20), SizedBox(width: 8), Text('Export CSV')],
                ),
              ),
            ],
          ),
        ],
      ),
      body: inventory.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textSecondary .withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  Text('No products yet', style: AppTextStyles.bodyLarge),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => context.push('/inventory/add'),
                    child: const Text('Add Product'),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: inventory.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final product = inventory[index];
                return _ProductCard(product: product);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/inventory/add'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return OpenContainer(
      transitionDuration: const Duration(milliseconds: 500),
      openBuilder: (context, _) => AddEditProductScreen(productId: product.id),
      closedElevation: 0,
      closedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      closedColor: Colors.transparent,
      closedBuilder: (context, openContainer) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.image_outlined, color: AppColors.textSecondary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: AppTextStyles.bodyLarge),
                  Text('SKU: ${product.sku}', style: AppTextStyles.caption),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accentLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          product.category,
                          style: AppTextStyles.caption.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('\$${product.price.toStringAsFixed(2)}', style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: product.isLowStock ? AppColors.error .withValues(alpha: 0.1) : AppColors.primary .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Qty: ${product.quantity}',
                    style: AppTextStyles.caption.copyWith(
                      color: product.isLowStock ? AppColors.error : AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
