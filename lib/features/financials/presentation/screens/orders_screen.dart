import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';
import 'package:invento/features/financials/domain/order.dart';

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<Order>>((ref) {
  final box = Hive.box<Order>('orders');
  return OrdersNotifier(box);
});

class OrdersNotifier extends StateNotifier<List<Order>> {
  final Box<Order> _box;
  OrdersNotifier(this._box) : super(_box.values.toList());

  void addOrder(Order order) {
    _box.put(order.id, order);
    state = _box.values.toList();
  }

  void updateOrderStatus(String id, OrderStatus status) {
    final order = _box.get(id);
    if (order != null) {
      _box.put(id, order.copyWith(status: status));
      state = _box.values.toList();
    }
  }
}

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(title: const Text('Orders (PO / SO)')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Placeholder for Create Order Screen
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Create Order UI coming soon.')));
        },
        child: const Icon(Icons.add_shopping_cart),
      ),
      body: orders.isEmpty
          ? const Center(child: Text('No orders created yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                final isPO = order.type == OrderType.purchase;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isPO ? AppColors.accent .withValues(alpha: 0.1) : AppColors.primary .withValues(alpha: 0.1),
                      child: Icon(isPO ? Icons.archive : Icons.unarchive, 
                                  color: isPO ? AppColors.accent : AppColors.primary),
                    ),
                    title: Text('${isPO ? 'PO' : 'SO'} #${order.referenceNumber}', style: AppTextStyles.bodyLarge),
                    subtitle: Text('${order.counterparty} • ${order.items.length} items'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('\$${order.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(order.status.name.toUpperCase(), 
                          style: TextStyle(
                            fontSize: 10,
                            color: order.status == OrderStatus.completed ? AppColors.success : Colors.orange
                          )),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
