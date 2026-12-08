import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/diagnostics/device_diagnostics_service.dart';
import '../../../core/errors/app_exception.dart';
import '../../../providers/inventory_provider.dart';
import '../../../providers/preferences_provider.dart';
import '../../../providers/repository_providers.dart';

/// Business preferences, sync diagnostics, and device environment screen.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _currencyController;
  late TextEditingController _taxController;
  late TextEditingController _thresholdController;
  late TextEditingController _syncUrlController;
  bool _offlineOnly = true;
  String? _syncStatusMessage;
  bool _checkingSync = false;
  DeviceDiagnosticsSnapshot? _diagnostics;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(preferencesProvider);
    _nameController = TextEditingController(text: prefs.businessName);
    _currencyController = TextEditingController(text: prefs.currencySymbol);
    _taxController = TextEditingController(
      text: prefs.taxRatePercent.toStringAsFixed(1),
    );
    _thresholdController = TextEditingController(
      text: prefs.defaultReorderThreshold.toString(),
    );
    _syncUrlController = TextEditingController(text: prefs.syncEndpointUrl);
    _offlineOnly = prefs.offlineOnlyMode;
    _loadDiagnostics();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    _taxController.dispose();
    _thresholdController.dispose();
    _syncUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadDiagnostics() async {
    try {
      final snapshot = await ref.read(deviceDiagnosticsServiceProvider).collect();
      if (mounted) {
        setState(() => _diagnostics = snapshot);
      }
    } catch (_) {
      // Ignore diagnostics failure on unsupported test platforms.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Store Profile & Defaults',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Business Name'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _currencyController,
                          decoration: const InputDecoration(
                            labelText: 'Currency Symbol',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _taxController,
                          decoration: const InputDecoration(
                            labelText: 'Sales Tax (%)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _thresholdController,
                    decoration: const InputDecoration(
                      labelText: 'Default Reorder Threshold',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Offline-First Mode'),
                    subtitle: const Text(
                      'Keep all sales and catalog edits local on device.',
                    ),
                    value: _offlineOnly,
                    onChanged: (val) => setState(() => _offlineOnly = val),
                  ),
                  if (!_offlineOnly) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _syncUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Remote Sync Endpoint URL',
                        hintText: 'https://api.example.com/health',
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _savePreferences,
                    child: const Text('Save Preferences'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Connectivity & Sync Check',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  if (_syncStatusMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        _syncStatusMessage!,
                        style: const TextStyle(color: StockFlowTheme.slateMuted),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: _checkingSync ? null : _checkSync,
                    icon: const Icon(Icons.sync),
                    label: Text(
                      _checkingSync ? 'Checking...' : 'Check Sync Readiness',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'App & Device Diagnostics',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  if (_diagnostics == null)
                    const Text(
                      'Diagnostics unavailable in this runtime.',
                      style: TextStyle(color: StockFlowTheme.slateMuted),
                    )
                  else ...[
                    Text('App: ${_diagnostics!.appName} v${_diagnostics!.version} (${_diagnostics!.buildNumber})'),
                    const SizedBox(height: 4),
                    Text('Platform: ${_diagnostics!.platformLabel}'),
                    const SizedBox(height: 4),
                    Text('Device: ${_diagnostics!.deviceModel}'),
                    const SizedBox(height: 4),
                    Text('OS: ${_diagnostics!.osVersion}'),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _savePreferences() async {
    final current = ref.read(preferencesProvider);
    final parsedTax = double.tryParse(_taxController.text.trim());
    final parsedThreshold = int.tryParse(_thresholdController.text.trim());

    if (_nameController.text.trim().isEmpty ||
        parsedTax == null ||
        parsedTax < 0 ||
        parsedThreshold == null ||
        parsedThreshold < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid store preferences.')),
      );
      return;
    }

    await ref.read(preferencesProvider.notifier).updatePreferences(
      current.copyWith(
        businessName: _nameController.text.trim(),
        currencySymbol: _currencyController.text.trim().isEmpty
            ? '\$'
            : _currencyController.text.trim(),
        taxRatePercent: parsedTax,
        defaultReorderThreshold: parsedThreshold,
        offlineOnlyMode: _offlineOnly,
        syncEndpointUrl: _syncUrlController.text.trim(),
      ),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preferences saved.')),
      );
    }
  }

  Future<void> _checkSync() async {
    setState(() {
      _checkingSync = true;
      _syncStatusMessage = null;
    });

    try {
      final count = ref.read(inventoryProvider).valueOrNull?.length ?? 0;
      final endpoint = _offlineOnly ? null : _syncUrlController.text.trim();
      final result = await ref
          .read(catalogSyncClientProvider)
          .checkConnectivityAndPrepareSync(
            localProductCount: count,
            customEndpoint: endpoint,
          );

      // Legacy health check ping when an endpoint URL is provided.
      if (endpoint != null && endpoint.isNotEmpty) {
        final uri = Uri.tryParse(endpoint);
        if (uri != null) {
          await ref.read(healthPingServiceProvider).pingEndpoint(uri);
        }
      }

      if (mounted) {
        setState(() {
          _syncStatusMessage =
              '${result.connectionLabel}: ${result.endpointMessage}';
        });
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() => _syncStatusMessage = e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _checkingSync = false);
      }
    }
  }
}
