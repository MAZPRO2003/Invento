import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
enum TransactionType {
  @HiveField(0)
  addition,
  @HiveField(1)
  removal,
  @HiveField(2)
  adjustment,
}

@HiveType(typeId: 2)
class InventoryTransaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String productId;

  @HiveField(2)
  final String productName;

  @HiveField(3)
  final int quantityChange;

  @HiveField(4)
  final TransactionType type;

  @HiveField(5)
  final String reason;

  @HiveField(6)
  final DateTime timestamp;

  @HiveField(7)
  final String? warehouseId;

  @HiveField(8)
  final String? serialNumber;

  InventoryTransaction({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantityChange,
    required this.type,
    required this.reason,
    required this.timestamp,
    this.warehouseId,
    this.serialNumber,
  });
}
