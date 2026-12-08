import 'package:hive/hive.dart';

import '../../models/product.dart';
import '../../models/sale.dart';

part 'hive_entities.g.dart';

@HiveType(typeId: 1)
class ProductHiveEntity extends HiveObject {
  ProductHiveEntity({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.costPrice,
    required this.sellingPrice,
    required this.quantity,
    required this.reorderThreshold,
    this.supplier,
    this.imageUrl,
    this.updatedAtMillis,
  });

  @HiveField(0)
  String id;

  @HiveField(1)
  String sku;

  @HiveField(2)
  String name;

  @HiveField(3)
  String category;

  @HiveField(4)
  double costPrice;

  @HiveField(5)
  double sellingPrice;

  @HiveField(6)
  int quantity;

  @HiveField(7)
  int reorderThreshold;

  @HiveField(8)
  String? supplier;

  @HiveField(9)
  String? imageUrl;

  @HiveField(10)
  int? updatedAtMillis;

  factory ProductHiveEntity.fromDomain(Product product) {
    return ProductHiveEntity(
      id: product.id,
      sku: product.sku,
      name: product.name,
      category: product.category,
      costPrice: product.costPrice,
      sellingPrice: product.sellingPrice,
      quantity: product.quantity,
      reorderThreshold: product.reorderThreshold,
      supplier: product.supplier,
      imageUrl: product.imageUrl,
      updatedAtMillis: product.updatedAt?.millisecondsSinceEpoch,
    );
  }

  Product toDomain() {
    return Product(
      id: id,
      sku: sku,
      name: name,
      category: category,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      quantity: quantity,
      reorderThreshold: reorderThreshold,
      supplier: supplier,
      imageUrl: imageUrl,
      updatedAt: updatedAtMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(updatedAtMillis!)
          : null,
    );
  }
}

@HiveType(typeId: 2)
class SaleItemHiveEntity extends HiveObject {
  SaleItemHiveEntity({
    required this.productId,
    required this.productName,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    required this.unitCost,
  });

  @HiveField(0)
  String productId;

  @HiveField(1)
  String productName;

  @HiveField(2)
  String category;

  @HiveField(3)
  int quantity;

  @HiveField(4)
  double unitPrice;

  @HiveField(5)
  double unitCost;

  factory SaleItemHiveEntity.fromDomain(SaleItem item) {
    return SaleItemHiveEntity(
      productId: item.productId,
      productName: item.productName,
      category: item.category,
      quantity: item.quantity,
      unitPrice: item.unitPrice,
      unitCost: item.unitCost,
    );
  }

  SaleItem toDomain() {
    return SaleItem(
      productId: productId,
      productName: productName,
      category: category,
      quantity: quantity,
      unitPrice: unitPrice,
      unitCost: unitCost,
    );
  }
}

@HiveType(typeId: 3)
class SaleTransactionHiveEntity extends HiveObject {
  SaleTransactionHiveEntity({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.taxAmount,
    required this.totalAmount,
    required this.paymentMethodIndex,
    required this.createdAtMillis,
    this.customerName,
    this.notes,
  });

  @HiveField(0)
  String id;

  @HiveField(1)
  List<SaleItemHiveEntity> items;

  @HiveField(2)
  double subtotal;

  @HiveField(3)
  double taxAmount;

  @HiveField(4)
  double totalAmount;

  @HiveField(5)
  int paymentMethodIndex;

  @HiveField(6)
  int createdAtMillis;

  @HiveField(7)
  String? customerName;

  @HiveField(8)
  String? notes;

  factory SaleTransactionHiveEntity.fromDomain(SaleTransaction sale) {
    return SaleTransactionHiveEntity(
      id: sale.id,
      items: sale.items.map(SaleItemHiveEntity.fromDomain).toList(),
      subtotal: sale.subtotal,
      taxAmount: sale.taxAmount,
      totalAmount: sale.totalAmount,
      paymentMethodIndex: sale.paymentMethod.index,
      createdAtMillis: sale.createdAt.millisecondsSinceEpoch,
      customerName: sale.customerName,
      notes: sale.notes,
    );
  }

  SaleTransaction toDomain() {
    final method =
        paymentMethodIndex >= 0 &&
                paymentMethodIndex < PaymentMethod.values.length
            ? PaymentMethod.values[paymentMethodIndex]
            : PaymentMethod.cash;
    return SaleTransaction(
      id: id,
      items: items.map((e) => e.toDomain()).toList(),
      subtotal: subtotal,
      taxAmount: taxAmount,
      totalAmount: totalAmount,
      paymentMethod: method,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      customerName: customerName,
      notes: notes,
    );
  }
}
