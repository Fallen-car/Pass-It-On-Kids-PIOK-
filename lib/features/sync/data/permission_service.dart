import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

/// Requests only the runtime permissions required for Nearby Connections and notifications (IR-2, FR-10.6).
class PermissionService {
  /// Checks whether all core nearby-discovery permissions are granted.
  Future<bool> hasNearbyPermissions() async {
    if (!Platform.isAndroid) return false;
    final scan = await Permission.bluetoothScan.isGranted;
    final adv = await Permission.bluetoothAdvertise.isGranted;
    final conn = await Permission.bluetoothConnect.isGranted;
    if (scan && adv && conn) return true;
    // On Android 11 and below, location covers Bluetooth discovery.
    final loc = await Permission.locationWhenInUse.isGranted;
    return loc;
  }

  /// Requests nearby Bluetooth/Wi-Fi permissions and returns whether discovery can run.
  Future<bool> requestNearbyPermissions() async {
    if (!Platform.isAndroid) return false;
    final results = await [
      Permission.bluetoothScan,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.nearbyWifiDevices,
      Permission.locationWhenInUse,
    ].request();

    final modernGranted =
        (results[Permission.bluetoothScan]?.isGranted ?? false) &&
            (results[Permission.bluetoothAdvertise]?.isGranted ?? false) &&
            (results[Permission.bluetoothConnect]?.isGranted ?? false);
    final legacyGranted =
        results[Permission.locationWhenInUse]?.isGranted ?? false;
    return modernGranted || legacyGranted;
  }

  /// Requests Android 13+ notification permission (FR-10.6).
  Future<bool> requestNotificationPermission() async {
    if (!Platform.isAndroid) return false;
    final status = await Permission.notification.request();
    return status.isGranted;
  }
}
