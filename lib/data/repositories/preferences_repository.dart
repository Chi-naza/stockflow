import '../../models/business_preferences.dart';
import '../datasources/preferences_storage_service.dart';

/// Repository managing store configuration and preferences.
class PreferencesRepository {
  PreferencesRepository(this._storage);

  final PreferencesStorageService _storage;

  BusinessPreferences getPreferences() => _storage.loadPreferences();

  Future<void> savePreferences(BusinessPreferences preferences) {
    return _storage.savePreferences(preferences);
  }
}
