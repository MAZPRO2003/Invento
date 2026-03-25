import 'package:hive/hive.dart';

part 'order.g.dart';

@HiveType(typeId: 6)
enum OrderType {
  @HiveField(0)
  purchase, // Inbound stock from supplier
  @HiveField(1)
  sales,    // Outbound stock to customer
}

@HiveType(typeId: 7)
enum OrderStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  completed,
  @HiveField(2)
  cancelled,
}

@HiveType(typeId: 8)
class OrderItem {
  @HiveField(0)
  final String productId;

  @HiveField(1)
  final String productName;

  @HiveField(2)
  final int quantity;

  @HiveField(3)
  final double price; // Purchase price or Selling price depending on OrderType

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });
}

@HiveType(typeId: 9)
class Order extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final OrderType type;

  @HiveField(2)
  final OrderStatus status;

  @HiveField(3)
  final List<OrderItem> items;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final String referenceNumber; // e.g., Invoice # or PO #

  @HiveField(6)
  final String counterparty; // Supplier name or Customer name

  @HiveField(7)
  final double totalAmount;

  Order({
    required this.id,
    required this.type,
    required this.status,
    required this.items,
    required this.createdAt,
    required this.referenceNumber,
    required this.counterparty,
    required this.totalAmount,
  });

  Order copyWith({
    String? id,
    OrderType? type,
    OrderStatus? status,
    List<OrderItem>? items,
    DateTime? createdAt,
    String? referenceNumber,
    String? counterparty,
    double? totalAmount,
  }) {
    return Order(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      counterparty: counterparty ?? this.counterparty,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }
}
