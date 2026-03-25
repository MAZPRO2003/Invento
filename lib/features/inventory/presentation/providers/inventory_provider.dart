import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:invento/features/inventory/domain/product.dart';
import 'package:invento/features/transactions/domain/transaction.dart';
import 'package:invento/features/transactions/presentation/providers/transactions_provider.dart';

final inventoryProvider = StateNotifierProvider<InventoryNotifier, List<Product>>((ref) {
  final box = Hive.box<Product>('products');
  final transactionsNotifier = ref.read(transactionsProvider.notifier);
  return InventoryNotifier(box, transactionsNotifier);
});

class InventoryNotifier extends StateNotifier<List<Product>> {
  final Box<Product> _box;
  final TransactionsNotifier _transactionsNotifier;

  InventoryNotifier(this._box, this._transactionsNotifier) : super(_box.values.toList());

  void addProduct(Product product) {
    if (_isDuplicate(product)) {
      throw Exception('A product with this SKU or Name already exists.');
    }
    
    _box.put(product.id, product);
    _logTransaction(product, product.quantity, TransactionType.addition, 'Initial stock');
    state = _box.values.toList();
  }

  void updateProduct(Product product) {
    if (_isDuplicate(product, excludeId: product.id)) {
      throw Exception('A product with this SKU or Name already exists.');
    }

    final oldProduct = _box.get(product.id);
    final diff = product.quantity - (oldProduct?.quantity ?? 0);
    
    _box.put(product.id, product);
    
    if (diff != 0) {
      _logTransaction(
        product, 
        diff.abs(), 
        diff > 0 ? TransactionType.addition : TransactionType.removal, 
        'Manual update',
        serialNumber: product.serialNumbers.isNotEmpty ? product.serialNumbers.last : null,
      );
    }
    
    // Check for reorder point
    if (product.isLowStock) {
      // ignore: avoid_print
      print('ALERT: ${product.name} has reached the reorder point!');
    }
    
    // Handle bundles: If a bundle is added/sold, update components
    if (product.isBundle && diff != 0) {
      for (final compId in product.bundleItems) {
        final compProduct = _box.get(compId);
        if (compProduct != null) {
          final updatedComp = compProduct.copyWith(quantity: compProduct.quantity + (diff));
          _box.put(compId, updatedComp);
          _logTransaction(
            updatedComp, 
            diff.abs(), 
            diff > 0 ? TransactionType.addition : TransactionType.removal, 
            'Bundle Component Update (Parent: ${product.name})'
          );
        }
      }
    }
    
    state = _box.values.toList();
  }

  void calculateABCCategories() {
    final products = _box.values.toList();
    if (products.isEmpty) return;

    // Calculate annual usage value (mock calculation: price * quantity)
    final List<Map<String, dynamic>> valuedProducts = products.map((p) {
      return {
        'product': p,
        'value': p.price * p.quantity,
      };
    }).toList();

    valuedProducts.sort((a, b) => (b['value'] as double).compareTo(a['value'] as double));

    final totalValue = valuedProducts.fold<double>(0, (sum, item) => sum + (item['value'] as double));
    double cumulativeValue = 0;

    for (var item in valuedProducts) {
      final product = item['product'] as Product;
      final value = item['value'] as double;
      cumulativeValue += value;
      
      final percentage = cumulativeValue / totalValue;
      String category = 'C';
      
      if (percentage <= 0.70) {
        category = 'A'; // Top 70% of value
      } else if (percentage <= 0.90) {
        category = 'B'; // Next 20% of value
      }

      _box.put(product.id, product.copyWith(abcCategory: category));
    }
    state = _box.values.toList();
  }

  bool _isDuplicate(Product product, {String? excludeId}) {
    return _box.values.any((p) {
      if (excludeId != null && p.id == excludeId) return false;
      return p.sku.toLowerCase() == product.sku.toLowerCase() || 
             p.name.toLowerCase() == product.name.toLowerCase();
    });
  }

  void deleteProduct(String id) {
    final product = _box.get(id);
    if (product != null) {
      _logTransaction(product, product.quantity, TransactionType.removal, 'Product deleted');
    }
    _box.delete(id);
    state = _box.values.toList();
  }

  void _logTransaction(Product product, int quantity, TransactionType type, String reason, {String? serialNumber}) {
    final transaction = InventoryTransaction(
      id: const Uuid().v4(),
      productId: product.id,
      productName: product.name,
      quantityChange: quantity,
      type: type,
      reason: reason,
      timestamp: DateTime.now(),
      warehouseId: product.warehouseId,
      serialNumber: serialNumber,
    );
    _transactionsNotifier.addTransaction(transaction);
  }

  Product? getProduct(String id) {
    return _box.get(id);
  }
}
