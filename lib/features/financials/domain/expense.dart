import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 5)
class Expense extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String description;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String category; // e.g., Rent, Electricity, Salaries

  @HiveField(5)
  final String warehouseId;

  Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.category,
    this.warehouseId = 'default',
  });
}
