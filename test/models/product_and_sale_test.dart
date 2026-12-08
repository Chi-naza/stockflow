import 'package:flutter_test/flutter_test.dart';
import 'package:stockflow/core/utils/formatters.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/models/sale.dart';

void main() {
  group('Product model', () {
    test('computes stockStatus accurately across thresholds', () {
      const healthy = Product(
        id: '1',
        sku: 'SKU-1',
        name: 'Espresso Beans',
        category: 'Beverages',
        costPrice: 5.0,
        sellingPrice: 12.0,
        quantity: 20,
        reorderThreshold: 5,
      );
      final low = healthy.copyWith(quantity: 5);
      final empty = healthy.copyWith(quantity: 0);

      expect(healthy.stockStatus, StockStatus.inStock);
      expect(low.stockStatus, StockStatus.lowStock);
      expect(empty.stockStatus, StockStatus.outOfStock);
    });

    test('computes retailValue, costValue, and JSON round-trip', () {
      const product = Product(
        id: 'p-10',
        sku: 'CF-010',
        name: 'Matcha Powder',
        category: 'Beverages',
        costPrice: 10.0,
        sellingPrice: 25.0,
        quantity: 4,
        reorderThreshold: 3,
        supplier: 'Kyoto Leaf',
      );

      expect(product.retailValue, 100.0);
      expect(product.costValue, 40.0);
      expect(product.unitMargin, 15.0);
      expect(product.marginPercent, 60.0);

      final roundTripped = Product.fromJson(product.toJson());
      expect(roundTripped, product);

      final marginTuple = StockFormatters.computeMargin(10.0, 25.0);
      expect(marginTuple.item1, 15.0);
      expect(marginTuple.item2, 60.0);
    });
  });

  group('SaleTransaction model', () {
    test('calculates totalUnits and estimatedProfit', () {
      final sale = SaleTransaction(
        id: 's-1',
        items: const [
          SaleItem(
            productId: 'p1',
            productName: 'Espresso',
            category: 'Beverages',
            quantity: 2,
            unitPrice: 15.0,
            unitCost: 8.0,
          ),
          SaleItem(
            productId: 'p2',
            productName: 'Croissant',
            category: 'Bakery',
            quantity: 3,
            unitPrice: 6.0,
            unitCost: 2.5,
          ),
        ],
        subtotal: 48.0,
        taxAmount: 3.6,
        totalAmount: 51.6,
        paymentMethod: PaymentMethod.card,
        createdAt: DateTime(2026, 5, 1, 10, 30),
      );

      expect(sale.totalUnits, 5);
      expect(sale.estimatedProfit, closeTo(24.5, 0.001));
    });
  });
}
