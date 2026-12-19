import 'dart:typed_data';

/// Result of processing a picked/captured photo (FR-12.2, FR-12.3).
class ProcessedPhoto {
  const ProcessedPhoto({
    required this.thumbBytes,
    required this.fullBytes,
    required this.fullHash,
    required this.width,
    required this.height,
    required this.mime,
  });

  final Uint8List thumbBytes;
  final Uint8List fullBytes;
  final Uint8List fullHash;
  final int width;
  final int height;
  final String mime;
}

/// Abstract photo processor (EXIF stripping + dual-tier compression) so tests
/// run cleanly without Android platform channels (FR-12.2, FR-12.3).
abstract interface class PhotoProcessor {
  Future<ProcessedPhoto> processPhoto(Uint8List rawBytes);
}
