import 'dart:io';

import 'package:battery_plus/battery_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_clock.dart';
import '../domain/battery_monitor.dart';

/// Real device battery monitor using `battery_plus` (FR-14.5).
class DeviceBatteryMonitor implements BatteryMonitor {
  DeviceBatteryMonitor({Battery? battery}) : _battery = battery ?? Battery();

  final Battery _battery;

  @override
  Future<int> getBatteryLevel() async {
    if (!Platform.isAndroid && !Platform.isIOS) return 100;
    try {
      return await _battery.batteryLevel;
    } catch (_) {
      return 100;
    }
  }

  @override
  Future<bool> isInBatterySaveMode() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _battery.isInBatterySaveMode;
    } catch (_) {
      return false;
    }
  }
}

/// Pure-Dart background duty-cycle & battery-saver decision logic (FR-14.4, FR-14.5, FR-14.6).
class BackgroundDutyCyclePolicy {
  BackgroundDutyCyclePolicy({
    required this.clock,
    required this.batteryMonitor,
  });

  final AppClock clock;
  final BatteryMonitor batteryMonitor;

  int? lastPeerFoundAtMs;
  int? lastReminderSentAtMs;

  /// Returns whether discovery should pause due to low battery (<15%) or Battery Saver (FR-14.5).
  Future<({bool shouldPause, String? reason})> checkBatteryPause() async {
    final level = await batteryMonitor.getBatteryLevel();
    if (level < AppConstants.bgMinBatteryPercent) {
      return (shouldPause: true, reason: 'Paused: battery below 15% ($level%)');
    }
    final saver = await batteryMonitor.isInBatterySaveMode();
    if (saver) {
      return (shouldPause: true, reason: 'Paused: Battery Saver is on');
    }
    return (shouldPause: false, reason: null);
  }

  /// Returns the rest interval: 2 minutes normally, 5 minutes after 30 min with no peer (FR-14.4).
  Duration nextRestDuration() {
    final last = lastPeerFoundAtMs;
    if (last == null) return AppConstants.bgRestDuration;
    final idleMs = clock.nowUtcMs() - last;
    if (idleMs >= AppConstants.bgIdleThreshold.inMilliseconds) {
      return AppConstants.bgIdleRestDuration;
    }
    return AppConstants.bgRestDuration;
  }

  /// Returns true if the 7-day background sharing reminder notification is due (FR-14.6).
  bool shouldSendReminder() {
    final now = clock.nowUtcMs();
    if (lastReminderSentAtMs == null) {
      lastReminderSentAtMs = now;
      return false;
    }
    if (now - lastReminderSentAtMs! >=
        AppConstants.bgReminderInterval.inMilliseconds) {
      lastReminderSentAtMs = now;
      return true;
    }
    return false;
  }
}
