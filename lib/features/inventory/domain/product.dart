import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 0)
class Product extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String sku;

  @HiveField(4)
  final String category;

  @HiveField(5)
  final double price;

  @HiveField(6)
  final int quantity;

  @HiveField(7)
  final int minQuantity;

  @HiveField(8)
  final String? imageUrl;

  @HiveField(9)
  final DateTime updatedAt;

  @HiveField(10, defaultValue: 'default')
  final String warehouseId;

  @HiveField(11, defaultValue: [])
  final List<String> serialNumbers;

  @HiveField(12)
  final String? brand;

  @HiveField(13)
  final double? weight;

  @HiveField(14)
  final String? dimensions; // Format: L x W x H

  @HiveField(15, defaultValue: [])
  final List<String> bundleItems; // List of component product IDs

  @HiveField(16, defaultValue: 'Uncategorized')
  final String abcCategory; // 'A', 'B', 'C', or 'Uncategorized'

  @HiveField(17, defaultValue: 0)
  final int safetyStock;

  // Derived landing cost (Base Price + Shipping/Customs buffer assumed at 10% for this example)
  double get landingCost => price * 1.10;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.sku,
    required this.category,
    required this.price,
    required this.quantity,
    required this.minQuantity,
    this.imageUrl,
    required this.updatedAt,
    this.warehouseId = 'default',
    this.serialNumbers = const [],
    this.brand,
    this.weight,
    this.dimensions,
    this.bundleItems = const [],
    this.abcCategory = 'Uncategorized',
    this.safetyStock = 0,
  });

  Product copyWith({
    String? name,
    String? description,
    String? sku,
    String? category,
    double? price,
    int? quantity,
    int? minQuantity,
    String? imageUrl,
    DateTime? updatedAt,
    String? warehouseId,
    List<String>? serialNumbers,
    String? brand,
    double? weight,
    String? dimensions,
    List<String>? bundleItems,
    String? abcCategory,
    int? safetyStock,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      minQuantity: minQuantity ?? this.minQuantity,
      imageUrl: imageUrl ?? this.imageUrl,
      updatedAt: updatedAt ?? this.updatedAt,
      warehouseId: warehouseId ?? this.warehouseId,
      serialNumbers: serialNumbers ?? this.serialNumbers,
      brand: brand ?? this.brand,
      weight: weight ?? this.weight,
      dimensions: dimensions ?? this.dimensions,
      bundleItems: bundleItems ?? this.bundleItems,
      abcCategory: abcCategory ?? this.abcCategory,
      safetyStock: safetyStock ?? this.safetyStock,
    );
  }

  bool get isLowStock => quantity <= (safetyStock > 0 ? safetyStock : minQuantity);
  bool get isBundle => bundleItems.isNotEmpty;
}
