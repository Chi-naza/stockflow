import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/business_preferences.dart';
import 'repository_providers.dart';

/// Manages business configuration state backed by `PreferencesRepository`.
class PreferencesNotifier extends Notifier<BusinessPreferences> {
  @override
  BusinessPreferences build() {
    return ref.watch(preferencesRepositoryProvider).getPreferences();
  }

  Future<void> updatePreferences(BusinessPreferences updated) async {
    await ref.read(preferencesRepositoryProvider).savePreferences(updated);
    state = updated;
  }
}

final preferencesProvider =
    NotifierProvider<PreferencesNotifier, BusinessPreferences>(
      PreferencesNotifier.new,
    );
