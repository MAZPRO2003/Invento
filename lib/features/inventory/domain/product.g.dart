// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 0;

  @override
  Product read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Product(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String,
      sku: fields[3] as String,
      category: fields[4] as String,
      price: fields[5] as double,
      quantity: fields[6] as int,
      minQuantity: fields[7] as int,
      imageUrl: fields[8] as String?,
      updatedAt: fields[9] as DateTime,
      warehouseId: fields[10] != null ? fields[10] as String : 'default',
      serialNumbers: fields[11] != null ? (fields[11] as List).cast<String>() : const [],
      brand: fields[12] as String?,
      weight: fields[13] as double?,
      dimensions: fields[14] as String?,
      bundleItems: fields[15] != null ? (fields[15] as List).cast<String>() : const [],
      abcCategory: fields[16] != null ? fields[16] as String : 'Uncategorized',
      safetyStock: fields[17] != null ? fields[17] as int : 0,
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.sku)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.price)
      ..writeByte(6)
      ..write(obj.quantity)
      ..writeByte(7)
      ..write(obj.minQuantity)
      ..writeByte(8)
      ..write(obj.imageUrl)
      ..writeByte(9)
      ..write(obj.updatedAt)
      ..writeByte(10)
      ..write(obj.warehouseId)
      ..writeByte(11)
      ..write(obj.serialNumbers)
      ..writeByte(12)
      ..write(obj.brand)
      ..writeByte(13)
      ..write(obj.weight)
      ..writeByte(14)
      ..write(obj.dimensions)
      ..writeByte(15)
      ..write(obj.bundleItems)
      ..writeByte(16)
      ..write(obj.abcCategory)
      ..writeByte(17)
      ..write(obj.safetyStock);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
