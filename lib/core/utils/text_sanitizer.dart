/// Text sanitization and formatting helpers (SEC-5, FR-1.4).
abstract final class TextSanitizer {
  // Strips C0/C1 control chars except newline (\n) and tab (\t), plus bidi overrides.
  static final RegExp _controlChars = RegExp(
    r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F-\x9F\u202A-\u202E\u2066-\u2069]',
  );

  /// Removes dangerous control and bidirectional override characters while
  /// keeping normal text and line breaks intact.
  static String sanitize(String input) {
    return input.replaceAll(_controlChars, '').trim();
  }

  /// Checks whether [input] contains disallowed control characters.
  static bool hasControlChars(String input) => _controlChars.hasMatch(input);

  /// Formats a duration into a compact human-readable string like "2h 15m",
  /// "3d", or "Expired".
  static String formatTimeRemaining(Duration remaining) {
    if (remaining.isNegative || remaining == Duration.zero) {
      return 'Expired';
    }
    if (remaining.inDays >= 1) {
      final hours = remaining.inHours % 24;
      return hours > 0 ? '${remaining.inDays}d ${hours}h left' : '${remaining.inDays}d left';
    }
    if (remaining.inHours >= 1) {
      final mins = remaining.inMinutes % 60;
      return mins > 0 ? '${remaining.inHours}h ${mins}m left' : '${remaining.inHours}h left';
    }
    if (remaining.inMinutes >= 1) {
      return '${remaining.inMinutes}m left';
    }
    return '<1m left';
  }

  /// Formats elapsed time since [timestampMs].
  static String formatRelativeAgo(int timestampMs, int nowMs) {
    final diff = Duration(milliseconds: nowMs - timestampMs);
    if (diff.isNegative) return 'Just now';
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  /// Formats a byte count into B / KB / MB.
  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Formats a duration preset label (FR-2.3).
  static String formatDurationPreset(Duration d) {
    if (d.inDays >= 1) {
      return d.inDays == 1 ? '24 hours' : '${d.inDays} days';
    }
    return d.inHours == 1 ? '1 hour' : '${d.inHours} hours';
  }
}

/// Validates UUID v4 format strictly (FR-2.4, FR-8.3).
abstract final class UuidValidator {
  static final RegExp _uuidV4 = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  static bool isValidV4(String id) => _uuidV4.hasMatch(id);
}
