// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_entities.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductHiveEntityAdapter extends TypeAdapter<ProductHiveEntity> {
  @override
  final int typeId = 1;

  @override
  ProductHiveEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductHiveEntity(
      id: fields[0] as String,
      sku: fields[1] as String,
      name: fields[2] as String,
      category: fields[3] as String,
      costPrice: fields[4] as double,
      sellingPrice: fields[5] as double,
      quantity: fields[6] as int,
      reorderThreshold: fields[7] as int,
      supplier: fields[8] as String?,
      imageUrl: fields[9] as String?,
      updatedAtMillis: fields[10] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, ProductHiveEntity obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.sku)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.costPrice)
      ..writeByte(5)
      ..write(obj.sellingPrice)
      ..writeByte(6)
      ..write(obj.quantity)
      ..writeByte(7)
      ..write(obj.reorderThreshold)
      ..writeByte(8)
      ..write(obj.supplier)
      ..writeByte(9)
      ..write(obj.imageUrl)
      ..writeByte(10)
      ..write(obj.updatedAtMillis);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductHiveEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SaleItemHiveEntityAdapter extends TypeAdapter<SaleItemHiveEntity> {
  @override
  final int typeId = 2;

  @override
  SaleItemHiveEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SaleItemHiveEntity(
      productId: fields[0] as String,
      productName: fields[1] as String,
      category: fields[2] as String,
      quantity: fields[3] as int,
      unitPrice: fields[4] as double,
      unitCost: fields[5] as double,
    );
  }

  @override
  void write(BinaryWriter writer, SaleItemHiveEntity obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.productName)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.unitPrice)
      ..writeByte(5)
      ..write(obj.unitCost);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleItemHiveEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SaleTransactionHiveEntityAdapter
    extends TypeAdapter<SaleTransactionHiveEntity> {
  @override
  final int typeId = 3;

  @override
  SaleTransactionHiveEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SaleTransactionHiveEntity(
      id: fields[0] as String,
      items: (fields[1] as List).cast<SaleItemHiveEntity>(),
      subtotal: fields[2] as double,
      taxAmount: fields[3] as double,
      totalAmount: fields[4] as double,
      paymentMethodIndex: fields[5] as int,
      createdAtMillis: fields[6] as int,
      customerName: fields[7] as String?,
      notes: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SaleTransactionHiveEntity obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.items)
      ..writeByte(2)
      ..write(obj.subtotal)
      ..writeByte(3)
      ..write(obj.taxAmount)
      ..writeByte(4)
      ..write(obj.totalAmount)
      ..writeByte(5)
      ..write(obj.paymentMethodIndex)
      ..writeByte(6)
      ..write(obj.createdAtMillis)
      ..writeByte(7)
      ..write(obj.customerName)
      ..writeByte(8)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleTransactionHiveEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
