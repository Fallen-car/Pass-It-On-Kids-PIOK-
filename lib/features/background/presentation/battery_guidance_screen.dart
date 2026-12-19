import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/l10n/app_strings.dart';

/// Manufacturer battery optimization guidance screen (FR-14.7).
class BatteryGuidanceScreen extends StatelessWidget {
  const BatteryGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsBatteryGuide)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Some Android phones aggressively pause background sharing to save battery. '
            'If nearby phones are not syncing while your screen is off, allow Pass It On '
            'to run without restrictions.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          const _OemTip(
            brand: 'Xiaomi / Redmi / POCO (MIUI / HyperOS)',
            tip: 'App Info → Battery saver → Choose "No restrictions".',
          ),
          const _OemTip(
            brand: 'Samsung (One UI)',
            tip: 'App Info → Battery → Choose "Unrestricted".',
          ),
          const _OemTip(
            brand: 'Oppo / Realme / OnePlus (ColorOS)',
            tip: 'App Info → Battery usage → Allow background activity.',
          ),
          const _OemTip(
            brand: 'Vivo / iQOO (Funtouch OS)',
            tip: 'App Info → Battery → High background power consumption.',
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: openAppSettings,
            icon: const Icon(Icons.settings_outlined),
            label: const Text('Open app settings'),
          ),
        ],
      ),
    );
  }
}

class _OemTip extends StatelessWidget {
  const _OemTip({required this.brand, required this.tip});
  final String brand;
  final String tip;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.phone_android_outlined),
        title: Text(brand),
        subtitle: Text(tip),
      ),
    );
  }
}
