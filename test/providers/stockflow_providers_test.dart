import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stockflow/data/datasources/local_storage_service.dart';
import 'package:stockflow/data/repositories/sales_repository.dart';
import 'package:stockflow/models/inventory_filter.dart';
import 'package:stockflow/models/product.dart';
import 'package:stockflow/models/sale.dart';
import 'package:stockflow/providers/analytics_provider.dart';
import 'package:stockflow/providers/inventory_provider.dart';
import 'package:stockflow/providers/preferences_provider.dart';
import 'package:stockflow/providers/repository_providers.dart';
import 'package:stockflow/providers/sales_provider.dart';

void main() {
  late InMemoryLocalStorageService storage;
  late SharedPreferences sharedPrefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'pref_business_name': 'Test Cafe',
      'pref_tax_rate_percent': 10.0,
    });
    sharedPrefs = await SharedPreferences.getInstance();
    storage = InMemoryLocalStorageService(
      initialProducts: const [
        Product(
          id: 'p1',
          sku: 'ESP-1',
          name: 'Espresso',
          category: 'Beverages',
          costPrice: 5.0,
          sellingPrice: 12.0,
          quantity: 10,
          reorderThreshold: 3,
        ),
        Product(
          id: 'p2',
          sku: 'CRO-1',
          name: 'Croissant',
          category: 'Bakery',
          costPrice: 2.0,
          sellingPrice: 5.0,
          quantity: 2,
          reorderThreshold: 5,
        ),
      ],
    );
  });

  ProviderContainer createContainer() {
    return ProviderContainer(
      overrides: [
        localStorageServiceProvider.overrideWithValue(storage),
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      ],
    );
  }

  test('InventoryNotifier add/update and filtering update providers', () async {
    final container = createContainer();
    addTearDown(container.dispose);

    final initial = await container.read(inventoryProvider.future);
    expect(initial.length, 2);

    await container.read(inventoryProvider.notifier).addProduct(
          sku: 'OAT-1',
          name: 'Oat Milk',
          category: 'Dairy & Alternatives',
          costPrice: 1.5,
          sellingPrice: 4.0,
          quantity: 15,
          reorderThreshold: 4,
        );

    final afterAdd = await container.read(inventoryProvider.future);
    expect(afterAdd.length, 3);

    container.read(inventoryFilterProvider.notifier).state =
        const InventoryFilter(stockOption: StockFilterOption.lowStock);
    final filtered = container.read(filteredInventoryProvider).valueOrNull;
    expect(filtered?.length, 1);
    expect(filtered?.first.id, 'p2');
  });

  test('SalesNotifier records sale, deducts stock, and updates analytics', () async {
    final container = createContainer();
    addTearDown(container.dispose);

    await container.read(inventoryProvider.future);
    await container.read(salesProvider.future);

    final prefs = container.read(preferencesProvider);
    expect(prefs.businessName, 'Test Cafe');

    await container.read(salesProvider.notifier).recordSale(
          cartEntries: const [SaleCartEntry(productId: 'p1', quantity: 3)],
          paymentMethod: PaymentMethod.card,
          customerName: 'Sam',
        );

    final updatedProduct = container.read(productByIdProvider('p1'));
    expect(updatedProduct?.quantity, 7);

    final summary = container.read(analyticsSummaryProvider);
    expect(summary.totalTransactions, 1);
    expect(summary.totalRevenue, closeTo(39.6, 0.001));
    expect(summary.totalProfit, closeTo(21.0, 0.001));
  });
}
