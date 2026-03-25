import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';
import 'package:invento/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:invento/features/inventory/domain/product.dart';

class StockTakeScreen extends ConsumerStatefulWidget {
  const StockTakeScreen({super.key});

  @override
  ConsumerState<StockTakeScreen> createState() => _StockTakeScreenState();
}

class _StockTakeScreenState extends ConsumerState<StockTakeScreen> {
  final Map<String, int> _countedQuantities = {};
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final inventory = ref.watch(inventoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit / Stock Take'),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : () => _submitAudit(inventory),
            child: const Text('Submit Count', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: inventory.isEmpty
          ? const Center(child: Text('No products to audit.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: inventory.length,
              itemBuilder: (context, index) {
                final product = inventory[index];
                final expectedQuantity = product.quantity;
                final countedQuantity = _countedQuantities[product.id];
                
                final hasDiscrepancy = countedQuantity != null && countedQuantity != expectedQuantity;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                        Text('SKU: ${product.sku}  |  Expected: $expectedQuantity', style: AppTextStyles.caption),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text('Physical Count: ', style: TextStyle(fontWeight: FontWeight.w500)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  hintText: 'Enter actual count',
                                  isDense: true,
                                ),
                                onChanged: (val) {
                                  setState(() {
                                    if (val.isEmpty) {
                                      _countedQuantities.remove(product.id);
                                    } else {
                                      _countedQuantities[product.id] = int.tryParse(val) ?? 0;
                                    }
                                  });
                                },
                              ),
                            ),
                            if (hasDiscrepancy) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.warning, color: AppColors.error),
                            ]
                          ],
                        ),
                        if (hasDiscrepancy)
                           Padding(
                             padding: const EdgeInsets.only(top: 8.0),
                             child: Text(
                               'Discrepancy: ${(countedQuantity - expectedQuantity).abs()} units (${countedQuantity > expectedQuantity ? "Surplus" : "Missing"})',
                               style: TextStyle(color: AppColors.error, fontSize: 12),
                             ),
                           ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _submitAudit(List<Product> inventory) {
    if (_countedQuantities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No counts entered.')));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final notifier = ref.read(inventoryProvider.notifier);
      for (final entry in _countedQuantities.entries) {
        final product = inventory.firstWhere((p) => p.id == entry.key);
        if (product.quantity != entry.value) {
           notifier.updateProduct(product.copyWith(quantity: entry.value));
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inventory counts updated based on audit.')));
      context.pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error submitting audit: $e')));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }
}
