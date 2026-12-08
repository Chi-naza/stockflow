import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../models/product.dart';
import '../../models/sale.dart';
import '../datasources/local_storage_service.dart';

/// Requested cart line item for recording a new sale.
class SaleCartEntry {
  const SaleCartEntry({
    required this.productId,
    required this.quantity,
  });

  final String productId;
  final int quantity;
}

/// Repository coordinating sales transactions and atomic inventory deduction.
class SalesRepository {
  SalesRepository({
    required LocalStorageService storage,
    Uuid? uuid,
  }) : _storage = storage,
       _uuid = uuid ?? const Uuid();

  final LocalStorageService _storage;
  final Uuid _uuid;

  Future<List<SaleTransaction>> getSalesHistory() async {
    return _storage.loadSales();
  }

  /// Validates stock for every requested item, deducts inventory, and persists the sale.
  Future<SaleTransaction> recordSale({
    required List<SaleCartEntry> cartEntries,
    required double taxRatePercent,
    required PaymentMethod paymentMethod,
    String? customerName,
    String? notes,
  }) async {
    if (cartEntries.isEmpty) {
      throw const ValidationException('Add at least one item to record a sale.');
    }

    // Aggregate duplicate product rows if present in the cart.
    final aggregated = <String, int>{};
    for (final entry in cartEntries) {
      if (entry.quantity <= 0) {
        throw const ValidationException('Item quantity must be greater than zero.');
      }
      aggregated[entry.productId] =
          (aggregated[entry.productId] ?? 0) + entry.quantity;
    }

    final loadedProducts = <String, Product>{};
    for (final productId in aggregated.keys) {
      final product = await _storage.getProductById(productId);
      if (product == null) {
        throw NotFoundException('Product "$productId" was not found.');
      }
      final requestedQty = aggregated[productId]!;
      if (product.quantity < requestedQty) {
        throw InsufficientStockException(
          productName: product.name,
          requested: requestedQty,
          available: product.quantity,
        );
      }
      loadedProducts[productId] = product;
    }

    final now = DateTime.now();
    final updatedProducts = <Product>[];
    final saleItems = <SaleItem>[];

    for (final entry in aggregated.entries) {
      final product = loadedProducts[entry.key]!;
      final qty = entry.value;

      updatedProducts.add(
        product.copyWith(
          quantity: product.quantity - qty,
          updatedAt: now,
        ),
      );
      saleItems.add(
        SaleItem(
          productId: product.id,
          productName: product.name,
          category: product.category,
          quantity: qty,
          unitPrice: product.sellingPrice,
          unitCost: product.costPrice,
        ),
      );
    }

    final subtotal = saleItems.fold<double>(
      0,
      (sum, item) => sum + item.lineTotal,
    );
    final taxAmount = subtotal * (taxRatePercent / 100.0);
    final totalAmount = subtotal + taxAmount;

    final transaction = SaleTransaction(
      id: _uuid.v4(),
      items: saleItems,
      subtotal: subtotal,
      taxAmount: taxAmount,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      createdAt: now,
      customerName: customerName?.trim().isEmpty == true
          ? null
          : customerName?.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
    );

    await _storage.saveProducts(updatedProducts);
    await _storage.saveSale(transaction);
    return transaction;
  }
}
