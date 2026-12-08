import 'package:shared_preferences/shared_preferences.dart';

import '../../models/business_preferences.dart';

/// Persists store preferences in key-value storage via `SharedPreferences`.
class PreferencesStorageService {
  PreferencesStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _keyBusinessName = 'pref_business_name';
  static const _keyCurrencySymbol = 'pref_currency_symbol';
  static const _keyTaxRate = 'pref_tax_rate_percent';
  static const _keyDefaultThreshold = 'pref_default_reorder_threshold';
  static const _keyOfflineOnly = 'pref_offline_only_mode';
  static const _keySyncUrl = 'pref_sync_endpoint_url';
  static const _keySeeded = 'pref_catalog_seeded';

  BusinessPreferences loadPreferences() {
    return BusinessPreferences(
      businessName:
          _prefs.getString(_keyBusinessName) ?? 'StockFlow Market',
      currencySymbol: _prefs.getString(_keyCurrencySymbol) ?? '\$',
      taxRatePercent: _prefs.getDouble(_keyTaxRate) ?? 7.5,
      defaultReorderThreshold: _prefs.getInt(_keyDefaultThreshold) ?? 10,
      offlineOnlyMode: _prefs.getBool(_keyOfflineOnly) ?? true,
      syncEndpointUrl: _prefs.getString(_keySyncUrl) ?? '',
    );
  }

  Future<void> savePreferences(BusinessPreferences prefs) async {
    await Future.wait([
      _prefs.setString(_keyBusinessName, prefs.businessName),
      _prefs.setString(_keyCurrencySymbol, prefs.currencySymbol),
      _prefs.setDouble(_keyTaxRate, prefs.taxRatePercent),
      _prefs.setInt(_keyDefaultThreshold, prefs.defaultReorderThreshold),
      _prefs.setBool(_keyOfflineOnly, prefs.offlineOnlyMode),
      _prefs.setString(_keySyncUrl, prefs.syncEndpointUrl),
    ]);
  }

  bool get isCatalogSeeded => _prefs.getBool(_keySeeded) ?? false;

  Future<void> markCatalogSeeded() => _prefs.setBool(_keySeeded, true);
}
