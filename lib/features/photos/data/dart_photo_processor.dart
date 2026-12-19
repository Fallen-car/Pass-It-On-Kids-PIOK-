import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../../core/constants/app_constants.dart';
import '../../identity/domain/crypto_service.dart';
import '../domain/photo_processor.dart';

/// Pure-Dart photo processor that decodes pixels (stripping all EXIF/GPS metadata),
/// creates a ≤ 256px / ≤ 24 KB thumbnail and a ≤ 1280px / ≤ 250 KB full JPEG
/// via stepwise quality reduction (FR-12.2, FR-12.3).
class DartPhotoProcessor implements PhotoProcessor {
  DartPhotoProcessor({required CryptoService crypto}) : _crypto = crypto;

  final CryptoService _crypto;

  @override
  Future<ProcessedPhoto> processPhoto(Uint8List rawBytes) async {
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw const FormatException('Could not decode selected image.');
    }

    // Re-encoding fresh pixel buffers strips all EXIF, GPS, and camera metadata (FR-12.2).
    final oriented = img.bakeOrientation(decoded);
    oriented.exif.clear();

    final thumbResized = _resizeLongestSide(
      oriented,
      AppConstants.thumbMaxDimensionPx,
    );
    final thumbBytes = _encodeWithinCap(
      thumbResized,
      maxBytes: AppConstants.thumbMaxBytes,
      startQuality: 78,
    );
    if (thumbBytes == null) {
      throw const FormatException(
        'Photo thumbnail could not be compressed under 24 KB.',
      );
    }

    final fullResized = _resizeLongestSide(
      oriented,
      AppConstants.fullMaxDimensionPx,
    );
    final fullBytes = _encodeWithinCap(
      fullResized,
      maxBytes: AppConstants.fullMaxBytes,
      startQuality: 85,
    );
    if (fullBytes == null) {
      throw const FormatException(
        'Photo could not be compressed under 250 KB.',
      );
    }

    final fullHash = await _crypto.sha256Bytes(fullBytes);
    return ProcessedPhoto(
      thumbBytes: thumbBytes,
      fullBytes: fullBytes,
      fullHash: fullHash,
      width: fullResized.width,
      height: fullResized.height,
      mime: 'image/jpeg',
    );
  }

  img.Image _resizeLongestSide(img.Image src, int maxDim) {
    final longest = src.width > src.height ? src.width : src.height;
    if (longest <= maxDim) return src.clone();
    if (src.width >= src.height) {
      return img.copyResize(src, width: maxDim);
    }
    return img.copyResize(src, height: maxDim);
  }

  Uint8List? _encodeWithinCap(
    img.Image image, {
    required int maxBytes,
    required int startQuality,
  }) {
    for (var q = startQuality; q >= 15; q -= 10) {
      final bytes = Uint8List.fromList(img.encodeJpg(image, quality: q));
      if (bytes.length <= maxBytes) return bytes;
    }
    return null;
  }
}
