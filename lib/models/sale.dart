import 'package:freezed_annotation/freezed_annotation.dart';

part 'sale.freezed.dart';
part 'sale.g.dart';

enum PaymentMethod {
  cash,
  card,
  transfer,
}

extension PaymentMethodLabel on PaymentMethod {
  String get displayName => switch (this) {
    PaymentMethod.cash => 'Cash',
    PaymentMethod.card => 'Card',
    PaymentMethod.transfer => 'Bank Transfer',
  };
}

/// Line item within a recorded sales transaction.
@freezed
class SaleItem with _$SaleItem {
  const SaleItem._();

  const factory SaleItem({
    required String productId,
    required String productName,
    required String category,
    required int quantity,
    required double unitPrice,
    required double unitCost,
  }) = _SaleItem;

  factory SaleItem.fromJson(Map<String, dynamic> json) =>
      _$SaleItemFromJson(json);

  double get lineTotal => unitPrice * quantity;

  double get lineCost => unitCost * quantity;

  double get lineProfit => lineTotal - lineCost;
}

/// Completed customer sale transaction persisted locally.
@freezed
class SaleTransaction with _$SaleTransaction {
  const SaleTransaction._();

  const factory SaleTransaction({
    required String id,
    required List<SaleItem> items,
    required double subtotal,
    required double taxAmount,
    required double totalAmount,
    required PaymentMethod paymentMethod,
    required DateTime createdAt,
    String? customerName,
    String? notes,
  }) = _SaleTransaction;

  factory SaleTransaction.fromJson(Map<String, dynamic> json) =>
      _$SaleTransactionFromJson(json);

  int get totalUnits => items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get estimatedProfit =>
      items.fold<double>(0, (sum, item) => sum + item.lineProfit);
}
