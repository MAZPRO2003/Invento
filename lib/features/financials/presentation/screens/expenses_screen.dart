import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';
import 'package:invento/features/financials/domain/expense.dart';
import 'package:intl/intl.dart';

final expensesProvider = StateNotifierProvider<ExpensesNotifier, List<Expense>>((ref) {
  final box = Hive.box<Expense>('expenses');
  return ExpensesNotifier(box);
});

class ExpensesNotifier extends StateNotifier<List<Expense>> {
  final Box<Expense> _box;
  ExpensesNotifier(this._box) : super(_box.values.toList());

  void addExpense(Expense expense) {
    _box.put(expense.id, expense);
    state = _box.values.toList();
  }
}

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  void _showAddExpenseDialog(BuildContext context, WidgetRef ref) {
    final descController = TextEditingController();
    final amountController = TextEditingController();
    String category = 'Rent';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: category,
              items: ['Rent', 'Electricity', 'Salaries', 'Supplies', 'Other']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => category = val ?? 'Other',
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (descController.text.isNotEmpty && amountController.text.isNotEmpty) {
                ref.read(expensesProvider.notifier).addExpense(
                  Expense(
                    id: const Uuid().v4(),
                    description: descController.text,
                    amount: double.tryParse(amountController.text) ?? 0,
                    date: DateTime.now(),
                    category: category,
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expensesProvider);
    expenses.sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: expenses.isEmpty
          ? const Center(child: Text('No expenses recorded.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final ex = expenses[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.error .withValues(alpha: 0.1),
                      child: const Icon(Icons.money_off, color: AppColors.error),
                    ),
                    title: Text(ex.description, style: AppTextStyles.bodyLarge),
                    subtitle: Text('${ex.category} • ${DateFormat('MMM dd, yyyy').format(ex.date)}'),
                    trailing: Text('-\$${ex.amount.toStringAsFixed(2)}', 
                      style: AppTextStyles.bodyLarge.copyWith(color: AppColors.error, fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
    );
  }
}
