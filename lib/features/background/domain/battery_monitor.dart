/// Abstract battery status monitor for background service pausing (FR-14.5).
abstract interface class BatteryMonitor {
  Future<int> getBatteryLevel();
  Future<bool> isInBatterySaveMode();
}
