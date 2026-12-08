import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Snapshot of app build metadata and device runtime details for support view.
class DeviceDiagnosticsSnapshot {
  const DeviceDiagnosticsSnapshot({
    required this.appName,
    required this.version,
    required this.buildNumber,
    required this.platformLabel,
    required this.deviceModel,
    required this.osVersion,
  });

  final String appName;
  final String version;
  final String buildNumber;
  final String platformLabel;
  final String deviceModel;
  final String osVersion;
}

/// Reads package metadata and host device diagnostics via platform plugins.
class DeviceDiagnosticsService {
  DeviceDiagnosticsService({
    DeviceInfoPlugin? deviceInfo,
  }) : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _deviceInfo;

  Future<DeviceDiagnosticsSnapshot> collect() async {
    final packageInfo = await PackageInfo.fromPlatform();
    String platformLabel = defaultTargetPlatform.name;
    String deviceModel = 'Unknown Device';
    String osVersion = 'Unknown OS';

    if (!kIsWeb && Platform.isAndroid) {
      final android = await _deviceInfo.androidInfo;
      platformLabel = 'Android';
      deviceModel = '${android.manufacturer} ${android.model}'.trim();
      osVersion = 'Android ${android.version.release} (API ${android.version.sdkInt})';
    } else if (!kIsWeb && Platform.isIOS) {
      final ios = await _deviceInfo.iosInfo;
      platformLabel = 'iOS';
      deviceModel = ios.utsname.machine;
      osVersion = '${ios.systemName} ${ios.systemVersion}';
    }

    return DeviceDiagnosticsSnapshot(
      appName: packageInfo.appName,
      version: packageInfo.version,
      buildNumber: packageInfo.buildNumber,
      platformLabel: platformLabel,
      deviceModel: deviceModel,
      osVersion: osVersion,
    );
  }
}
