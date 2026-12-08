import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/diagnostics/device_diagnostics_service.dart';
import '../core/logging/app_logger.dart';
import '../core/network/catalog_sync_client.dart';
import '../core/network/health_ping_service.dart';
import '../data/datasources/local_storage_service.dart';
import '../data/datasources/preferences_storage_service.dart';
import '../data/repositories/inventory_repository.dart';
import '../data/repositories/preferences_repository.dart';
import '../data/repositories/sales_repository.dart';

final appLoggerProvider = Provider<AppLogger>((ref) => AppLogger());

/// Overridden at app startup in `main.dart` or inside widget tests.
final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('localStorageServiceProvider must be overridden.');
});

/// Overridden at app startup in `main.dart` or inside widget tests.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden.');
});

final preferencesStorageServiceProvider = Provider<PreferencesStorageService>((
  ref,
) {
  return PreferencesStorageService(ref.watch(sharedPreferencesProvider));
});

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepository(
    storage: ref.watch(localStorageServiceProvider),
  );
});

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  return SalesRepository(
    storage: ref.watch(localStorageServiceProvider),
  );
});

final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  return PreferencesRepository(ref.watch(preferencesStorageServiceProvider));
});

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 6),
    ),
  );
});

final catalogSyncClientProvider = Provider<CatalogSyncClient>((ref) {
  return CatalogSyncClient(
    dio: ref.watch(dioProvider),
    connectivity: Connectivity(),
    logger: ref.watch(appLoggerProvider),
  );
});

final healthPingServiceProvider = Provider<HealthPingService>((ref) {
  final service = HealthPingService();
  ref.onDispose(service.dispose);
  return service;
});

final deviceDiagnosticsServiceProvider = Provider<DeviceDiagnosticsService>((
  ref,
) {
  return DeviceDiagnosticsService();
});
