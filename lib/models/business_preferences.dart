import 'package:equatable/equatable.dart';

/// Persisted store configuration and preference settings.
class BusinessPreferences extends Equatable {
  const BusinessPreferences({
    this.businessName = 'StockFlow Market',
    this.currencySymbol = '\$',
    this.taxRatePercent = 7.5,
    this.defaultReorderThreshold = 10,
    this.offlineOnlyMode = true,
    this.syncEndpointUrl = '',
  });

  final String businessName;
  final String currencySymbol;
  final double taxRatePercent;
  final int defaultReorderThreshold;
  final bool offlineOnlyMode;
  final String syncEndpointUrl;

  BusinessPreferences copyWith({
    String? businessName,
    String? currencySymbol,
    double? taxRatePercent,
    int? defaultReorderThreshold,
    bool? offlineOnlyMode,
    String? syncEndpointUrl,
  }) {
    return BusinessPreferences(
      businessName: businessName ?? this.businessName,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      taxRatePercent: taxRatePercent ?? this.taxRatePercent,
      defaultReorderThreshold:
          defaultReorderThreshold ?? this.defaultReorderThreshold,
      offlineOnlyMode: offlineOnlyMode ?? this.offlineOnlyMode,
      syncEndpointUrl: syncEndpointUrl ?? this.syncEndpointUrl,
    );
  }

  @override
  List<Object?> get props => [
    businessName,
    currencySymbol,
    taxRatePercent,
    defaultReorderThreshold,
    offlineOnlyMode,
    syncEndpointUrl,
  ];
}
