import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../errors/app_exception.dart';
import '../logging/app_logger.dart';

/// Result returned when checking sync readiness or pushing catalog snapshots.
class SyncStatusResult {
  const SyncStatusResult({
    required this.isOnline,
    required this.connectionLabel,
    required this.syncedCount,
    required this.checkedAt,
    this.endpointMessage,
  });

  final bool isOnline;
  final String connectionLabel;
  final int syncedCount;
  final DateTime checkedAt;
  final String? endpointMessage;
}

/// Optional remote backup/sync client built on Dio and ConnectivityPlus.
class CatalogSyncClient {
  CatalogSyncClient({
    required Dio dio,
    required Connectivity connectivity,
    required AppLogger logger,
  }) : _dio = dio,
       _connectivity = connectivity,
       _logger = logger;

  final Dio _dio;
  final Connectivity _connectivity;
  final AppLogger _logger;

  Future<SyncStatusResult> checkConnectivityAndPrepareSync({
    required int localProductCount,
    String? customEndpoint,
  }) async {
    final result = await _connectivity.checkConnectivity();
    final isOnline = result != ConnectivityResult.none;
    final label = switch (result) {
      ConnectivityResult.wifi => 'Wi-Fi',
      ConnectivityResult.mobile => 'Mobile Data',
      ConnectivityResult.ethernet => 'Ethernet',
      ConnectivityResult.vpn => 'VPN',
      ConnectivityResult.bluetooth => 'Bluetooth',
      ConnectivityResult.other => 'Connected',
      ConnectivityResult.none => 'Offline',
    };

    if (!isOnline || customEndpoint == null || customEndpoint.trim().isEmpty) {
      return SyncStatusResult(
        isOnline: isOnline,
        connectionLabel: label,
        syncedCount: 0,
        checkedAt: DateTime.now(),
        endpointMessage: isOnline
            ? 'Local-first mode active (no remote sync URL configured).'
            : 'Device is offline; changes are queued locally.',
      );
    }

    try {
      final response = await _dio.get<dynamic>(
        customEndpoint.trim(),
        options: Options(
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      _logger.info('Catalog sync ping status: ${response.statusCode}');
      return SyncStatusResult(
        isOnline: true,
        connectionLabel: label,
        syncedCount: localProductCount,
        checkedAt: DateTime.now(),
        endpointMessage: 'Endpoint reachable (HTTP ${response.statusCode}).',
      );
    } on DioException catch (err, st) {
      _logger.warning('Catalog sync check failed', err);
      throw NetworkSyncException(
        'Catalog sync endpoint unreachable: ${err.message ?? 'network error'}',
        cause: st,
      );
    }
  }
}
