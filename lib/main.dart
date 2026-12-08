import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/logging/app_logger.dart';
import 'data/datasources/hive_entities.dart';
import 'data/datasources/local_storage_service.dart';
import 'data/datasources/preferences_storage_service.dart';
import 'data/datasources/seed_loader.dart';
import 'providers/repository_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final logger = AppLogger();

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(ProductHiveEntityAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(SaleItemHiveEntityAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(SaleTransactionHiveEntityAdapter());
  }

  final productsBox = await Hive.openBox<ProductHiveEntity>('products_box');
  final salesBox = await Hive.openBox<SaleTransactionHiveEntity>('sales_box');
  final sharedPrefs = await SharedPreferences.getInstance();

  final localStorage = HiveLocalStorageService(
    productsBox: productsBox,
    salesBox: salesBox,
  );
  final prefsStorage = PreferencesStorageService(sharedPrefs);

  if (!prefsStorage.isCatalogSeeded && productsBox.isEmpty) {
    try {
      final loader = SeedCatalogLoader();
      final seedProducts = await loader.loadSeedProducts();
      final seedSales = loader.buildInitialSampleSales(seedProducts);
      await localStorage.saveProducts(seedProducts);
      await localStorage.saveSales(seedSales);
      await prefsStorage.markCatalogSeeded();
      logger.info('Seeded ${seedProducts.length} products into StockFlow.');
    } catch (e, st) {
      logger.error('Failed to seed initial catalog', e, st);
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorage),
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      ],
      child: const StockFlowApp(),
    ),
  );
}
