import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

/// Inventory stock health level derived from quantity and threshold.
enum StockStatus {
  inStock,
  lowStock,
  outOfStock,
}

/// Core inventory product model used across StockFlow.
@freezed
class Product with _$Product {
  const Product._();

  const factory Product({
    required String id,
    required String sku,
    required String name,
    required String category,
    required double costPrice,
    required double sellingPrice,
    required int quantity,
    required int reorderThreshold,
    String? supplier,
    String? imageUrl,
    DateTime? updatedAt,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);

  StockStatus get stockStatus {
    if (quantity <= 0) {
      return StockStatus.outOfStock;
    }
    if (quantity <= reorderThreshold) {
      return StockStatus.lowStock;
    }
    return StockStatus.inStock;
  }

  double get retailValue => sellingPrice * quantity;

  double get costValue => costPrice * quantity;

  double get unitMargin => sellingPrice - costPrice;

  double get marginPercent =>
      sellingPrice <= 0 ? 0 : ((sellingPrice - costPrice) / sellingPrice) * 100;
}
