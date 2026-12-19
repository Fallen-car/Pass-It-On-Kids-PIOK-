/// Clock abstraction so expiry, future-dated validation, and tests are deterministic.
abstract interface class AppClock {
  /// Current time in UTC.
  DateTime nowUtc();

  /// Current time in UTC epoch milliseconds.
  int nowUtcMs() => nowUtc().millisecondsSinceEpoch;
}

/// Real system clock.
class SystemClock implements AppClock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  int nowUtcMs() => DateTime.now().toUtc().millisecondsSinceEpoch;
}
