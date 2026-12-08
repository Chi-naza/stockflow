import 'package:flutter_test/flutter_test.dart';
import 'package:stockflow/core/errors/app_exception.dart';
import 'package:stockflow/data/datasources/local_storage_service.dart';
import 'package:stockflow/data/repositories/inventory_repository.dart';
import 'package:stockflow/data/repositories/sales_repository.dart';
import 'package:stockflow/models/inventory_filter.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/models/sale.dart';

void main() {
  late InMemoryLocalStorageService storage;
  late InventoryRepository inventoryRepo;
  late SalesRepository salesRepo;

  setUp(() {
    storage = InMemoryLocalStorageService(
      initialProducts: const [
        Product(
          id: 'p1',
          sku: 'CF-01',
          name: 'House Espresso',
          category: 'Beverages',
          costPrice: 6.0,
          sellingPrice: 14.0,
          quantity: 12,
          reorderThreshold: 5,
          supplier: 'Roast Co',
        ),
        Product(
          id: 'p2',
          sku: 'BK-02',
          name: 'Sourdough Bread',
          category: 'Bakery',
          costPrice: 2.0,
          sellingPrice: 6.0,
          quantity: 3,
          reorderThreshold: 5,
        ),
      ],
    );
    inventoryRepo = InventoryRepository(storage: storage);
    salesRepo = SalesRepository(storage: storage);
  });

  group('InventoryRepository', () {
    test('adds, updates, adjusts stock, and deletes products', () async {
      final created = await inventoryRepo.addProduct(
        sku: 'pk-99',
        name: 'Paper Sleeves',
        category: 'Packaging',
        costPrice: 3.0,
        sellingPrice: 8.0,
        quantity: 25,
        reorderThreshold: 5,
      );

      expect(created.sku, 'PK-99');
      expect((await inventoryRepo.getAllProducts()).length, 3);

      final updated = await inventoryRepo.updateProduct(
        created.copyWith(name: 'Kraft Paper Sleeves'),
      );
      expect(updated.name, 'Kraft Paper Sleeves');

      final adjusted = await inventoryRepo.adjustStock(created.id, -5);
      expect(adjusted.quantity, 20);

      await inventoryRepo.deleteProduct(created.id);
      expect((await inventoryRepo.getAllProducts()).length, 2);
    });

    test('filters products by search query and stock status', () async {
      final lowStock = await inventoryRepo.filterProducts(
        const InventoryFilter(stockOption: StockFilterOption.lowStock),
      );
      expect(lowStock.length, 1);
      expect(lowStock.first.id, 'p2');

      final byQuery = await inventoryRepo.filterProducts(
        const InventoryFilter(searchQuery: 'roast'),
      );
      expect(byQuery.length, 1);
      expect(byQuery.first.id, 'p1');
    });
  });

  group('SalesRepository', () {
    test('records a sale and deducts product inventory atomically', () async {
      final sale = await salesRepo.recordSale(
        cartEntries: const [
          SaleCartEntry(productId: 'p1', quantity: 2),
          SaleCartEntry(productId: 'p2', quantity: 1),
        ],
        taxRatePercent: 10.0,
        paymentMethod: PaymentMethod.cash,
        customerName: 'Alex Rivera',
      );

      expect(sale.subtotal, 34.0);
      expect(sale.taxAmount, closeTo(3.4, 0.001));
      expect(sale.totalAmount, closeTo(37.4, 0.001));

      final p1After = await inventoryRepo.getProductById('p1');
      final p2After = await inventoryRepo.getProductById('p2');
      expect(p1After.quantity, 10);
      expect(p2After.quantity, 2);

      final history = await salesRepo.getSalesHistory();
      expect(history.length, 1);
    });

    test('throws InsufficientStockException and leaves stock unchanged', () async {
      await expectLater(
        () => salesRepo.recordSale(
          cartEntries: const [
            SaleCartEntry(productId: 'p2', quantity: 10),
          ],
          taxRatePercent: 5.0,
          paymentMethod: PaymentMethod.card,
        ),
        throwsA(isA<InsufficientStockException>()),
      );

      final p2After = await inventoryRepo.getProductById('p2');
      expect(p2After.quantity, 3);
      expect(await salesRepo.getSalesHistory(), isEmpty);
    });
  });
}
