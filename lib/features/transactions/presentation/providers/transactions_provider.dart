import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:invento/features/transactions/domain/transaction.dart';

final transactionsProvider = StateNotifierProvider<TransactionsNotifier, List<InventoryTransaction>>((ref) {
  final box = Hive.box<InventoryTransaction>('transactions');
  return TransactionsNotifier(box);
});

class TransactionsNotifier extends StateNotifier<List<InventoryTransaction>> {
  final Box<InventoryTransaction> _box;

  TransactionsNotifier(this._box) : super(_box.values.toList());

  void addTransaction(InventoryTransaction transaction) {
    _box.put(transaction.id, transaction);
    state = _box.values.toList();
  }

  List<InventoryTransaction> getTransactionsForProduct(String productId) {
    return state.where((t) => t.productId == productId).toList();
  }
}
