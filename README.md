# StockFlow

StockFlow is a mobile inventory and sales management application for small businesses built with Flutter. It supports local-first product catalog management, stock-level tracking, search and filtering, point-of-sale checkout with automatic inventory deduction, sales history, revenue/category analytics, and configurable business preferences.

## Original Environment & Platform Baseline

- **Flutter SDK:** `3.38.7` (channel `stable`) — configured in `.fvmrc`
- **Dart SDK:** `3.10.7` (`pubspec.yaml` constraint: `^3.10.0`)
- **Minimum Supported Android SDK:** `24` (Android 7.0 Nougat) — explicitly pinned in `android/app/build.gradle.kts` (`stockFlowMinSdk = 24`)
- **Target Android SDK:** `34`
- **Android Build Tooling:** AGP `8.6.0`, Gradle `8.10.2`, Kotlin `2.0.21`, Java `17`
- **Minimum Supported iOS Deployment Target:** `12.0` — configured in `ios/Podfile` and `ios/Runner.xcodeproj/project.pbxproj` (`IPHONEOS_DEPLOYMENT_TARGET = 12.0`)

## Getting Started

### 1. Install dependencies

Using FVM (recommended to match the original baseline SDK):

```bash
fvm flutter pub get
```

Or directly with the matching Flutter `3.38.7` binary:

```bash
flutter pub get
```

### 2. Run code generation (if modifying models or Hive entities)

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

### 3. Run the application

```bash
fvm flutter run
```

### 4. Run static analysis and tests

```bash
fvm flutter analyze
fvm flutter test
```

### 5. Build the Android release artifact

APK:

```bash
fvm flutter build apk --release
```

App Bundle:

```bash
fvm flutter build appbundle --release
```

### 6. Measure the baseline release build size

Measure the universal APK size:

```bash
ls -lh build/app/outputs/flutter-apk/app-release.apk
wc -c build/app/outputs/flutter-apk/app-release.apk
```

Generate a per-ABI size breakdown (e.g., `android-arm64`):

```bash
fvm flutter build apk --release --analyze-size --target-platform android-arm64
```

## Dependency Inventory

Versions below list the `pubspec.yaml` constraint alongside the resolved baseline version in `pubspec.lock`.

### Runtime Dependencies

| Package | Constraint | Resolved | Purpose in StockFlow |
| --- | --- | --- | --- |
| `flutter` | `sdk: flutter` | `0.0.0` | Core Flutter framework |
| `flutter_riverpod` | `^2.6.1` | `2.6.1` | Application state management (`AsyncNotifier`, `Notifier`, `Provider`) |
| `go_router` | `^14.8.1` | `14.8.1` | Declarative navigation and bottom-bar `StatefulShellRoute` |
| `hive` | `^2.2.3` | `2.2.3` | Local NoSQL key-value/object persistence engine |
| `hive_flutter` | `^1.1.0` | `1.1.0` | Flutter initialization helper for Hive |
| `shared_preferences` | `^2.3.5` | `2.5.5` | Key-value storage for store preferences and seed flag |
| `dio` | `^5.7.0` | `5.11.1` | HTTP client used by `CatalogSyncClient` |
| `http` | `^1.2.2` | `1.6.0` | HTTP client used by `HealthPingService` |
| `freezed_annotation` | `^2.4.4` | `2.4.4` | Annotations for immutable `Product` and `SaleTransaction` models |
| `json_annotation` | `^4.9.0` | `4.9.0` | Annotations for JSON serialization |
| `equatable` | `^2.0.7` | `2.1.0` | Value equality for `BusinessPreferences`, `InventoryFilter`, and `AnalyticsSummary` |
| `tuple` | `^2.0.2` | `2.0.2` | Margin pair return type in `StockFormatters.computeMargin` |
| `flutter_form_builder` | `^10.1.0` | `10.3.0+2` | Form state management in `ProductFormScreen` |
| `form_builder_validators` | `^11.0.0` | `11.3.0` | Field validation rules in `ProductFormScreen` |
| `intl` | `^0.20.2` | `0.20.2` | Currency and date formatting in `StockFormatters` |
| `fl_chart` | `^0.69.2` | `0.69.2` | 7-day revenue bar chart and category pie chart in `AnalyticsScreen` |
| `cached_network_image` | `^3.4.1` | `3.4.1` | Remote thumbnail loading and caching in `ProductThumbnail` |
| `font_awesome_flutter` | `^10.8.0` | `10.12.0` | KPI card icons in `DashboardScreen` |
| `cupertino_icons` | `^1.0.8` | `1.0.9` | Default iOS-style icon font asset |
| `logger` | `^2.5.0` | `2.8.0` | Diagnostic console logging (`AppLogger`) |
| `uuid` | `^4.5.1` | `4.6.0` | Unique ID generation for products and sales |

### Development Dependencies

| Package | Constraint | Resolved | Purpose in StockFlow |
| --- | --- | --- | --- |
| `flutter_test` | `sdk: flutter` | `0.0.0` | Unit and widget testing framework |
| `flutter_lints` | `^4.0.0` | `4.0.0` | Dart/Flutter lint rules in `analysis_options.yaml` |
| `pedantic` | `^1.11.1` | `1.11.1` | Legacy lint dependency (`discontinued` on pub.dev) |
| `mocktail` | `^1.0.4` | `1.0.5` | Test mocking support |

### Code-Generation Dependencies

| Package | Constraint | Resolved | Purpose in StockFlow |
| --- | --- | --- | --- |
| `build_runner` | `^2.4.11` | `2.4.13` | Build orchestration for generated `.freezed.dart` and `.g.dart` files |
| `freezed` | `^2.5.2` | `2.5.2` | Generates immutable model classes (`Product`, `SaleItem`, `SaleTransaction`) |
| `json_serializable` | `^6.8.0` | `6.8.0` | Generates `fromJson`/`toJson` serialization |
| `hive_generator` | `^2.0.1` | `2.0.1` | Generates Hive `TypeAdapter` implementations in `hive_entities.g.dart` |

### Platform-Specific Dependencies

| Package | Constraint | Resolved | Purpose in StockFlow |
| --- | --- | --- | --- |
| `device_info_plus` | `^10.1.2` | `10.1.2` | Reads Android/iOS device model and OS version in `DeviceDiagnosticsService` |
| `package_info_plus` | `^8.0.2` | `8.3.1` | Reads app name, version, and build number in `DeviceDiagnosticsService` |
| `connectivity_plus` | `^5.0.2` | `5.0.2` | Checks network connectivity before catalog sync in `CatalogSyncClient` |
| `path_provider` | transitive (`hive_flutter`, `flutter_cache_manager`) | `2.1.6` | Resolves local app directories on Android and iOS |
| `sqflite` | transitive (`flutter_cache_manager` via `cached_network_image`) | `2.4.2+1` | SQLite cache index storage for `flutter_cache_manager` |
| `shared_preferences_android` / `shared_preferences_foundation` | transitive (`shared_preferences`) | `2.4.23` / `2.5.7` | Native Android/iOS preference backends |

## Baseline Validation Snapshot (Flutter 3.38.7 / Dart 3.10.7)

- `fvm flutter pub get`: Succeeded (`1 package is discontinued`, `71 packages have newer versions incompatible with dependency constraints`).
- `fvm dart run build_runner build --delete-conflicting-outputs`: Succeeded (generated `.freezed.dart` and `.g.dart` outputs).
- `fvm flutter analyze`: Passed (`No issues found!`).
- `fvm flutter test`: Passed (`13` tests across models, repositories, Riverpod providers, and widget flows).
- `fvm flutter build apk --release`: Succeeded (`55,581,120` bytes / `55.6MB` universal release APK).
- `fvm flutter build apk --release --analyze-size --target-platform android-arm64`: Succeeded (`19.8MB` arm64 release APK).
