import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:invento/features/transactions/presentation/providers/transactions_provider.dart';
import 'package:invento/features/transactions/domain/transaction.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';

class TransactionHistoryScreen extends ConsumerWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider).reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock History'),
      ),
      body: transactions.isEmpty
          ? Center(
              child: Text('No stock movements yet', style: AppTextStyles.bodyMedium),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              separatorBuilder: (context, index) => const Divider(height: 24, color: AppColors.border),
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return Row(
                  children: [
                    _buildIcon(transaction.type),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(transaction.productName, style: AppTextStyles.bodyLarge),
                          Text(transaction.reason, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${transaction.type == TransactionType.removal ? "-" : "+"}${transaction.quantityChange}',
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _getColor(transaction.type),
                          ),
                        ),
                        Text(
                          DateFormat('MMM dd, HH:mm').format(transaction.timestamp),
                          style: AppTextStyles.caption.copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildIcon(TransactionType type) {
    IconData icon;
    Color color;
    switch (type) {
      case TransactionType.addition:
        icon = Icons.add_circle_outline;
        color = AppColors.success;
        break;
      case TransactionType.removal:
        icon = Icons.remove_circle_outline;
        color = AppColors.error;
        break;
      case TransactionType.adjustment:
        icon = Icons.sync_problem;
        color = AppColors.warning;
        break;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color .withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Color _getColor(TransactionType type) {
    switch (type) {
      case TransactionType.addition:
        return AppColors.success;
      case TransactionType.removal:
        return AppColors.error;
      case TransactionType.adjustment:
        return AppColors.warning;
    }
  }
}
