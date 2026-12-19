import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pass_it_on/core/constants/app_constants.dart';
import 'package:pass_it_on/core/utils/app_clock.dart';
import 'package:pass_it_on/features/background/data/background_sync_controller.dart';
import 'package:pass_it_on/features/background/domain/battery_monitor.dart';
import 'package:pass_it_on/features/identity/domain/crypto_service.dart';
import 'package:pass_it_on/features/photos/data/dart_photo_processor.dart';
import 'package:pass_it_on/features/photos/data/image_blob_store.dart';
import 'package:pass_it_on/features/posts/data/app_database.dart';

class _FakeBattery implements BatteryMonitor {
  int level = 80;
  bool saver = false;

  @override
  Future<int> getBatteryLevel() async => level;

  @override
  Future<bool> isInBatterySaveMode() async => saver;
}

class _MutableClock implements AppClock {
  _MutableClock(this._now);
  DateTime _now;

  @override
  DateTime nowUtc() => _now;

  @override
  int nowUtcMs() => _now.millisecondsSinceEpoch;

  void advance(Duration d) => _now = _now.add(d);
}

void main() {
  test('DartPhotoProcessor resizes & compresses within SRS caps (FR-12.3)', () async {
    final crypto = CryptoService();
    final processor = DartPhotoProcessor(crypto: crypto);

    final bigImage = img.Image(width: 1600, height: 1200);
    img.fill(bigImage, color: img.ColorRgb8(40, 120, 180));
    final raw = Uint8List.fromList(img.encodeJpg(bigImage, quality: 95));

    final processed = await processor.processPhoto(raw);
    expect(processed.thumbBytes.length, lessThanOrEqualTo(AppConstants.thumbMaxBytes));
    expect(processed.fullBytes.length, lessThanOrEqualTo(AppConstants.fullMaxBytes));
    expect(processed.fullHash.length, 32);
    expect(processed.width, lessThanOrEqualTo(AppConstants.fullMaxDimensionPx));
    expect(processed.height, lessThanOrEqualTo(AppConstants.fullMaxDimensionPx));
  });

  test('ImageBlobStore verifies SHA-256 and evicts oldest blobs (FR-12.5, FR-12.9)', () async {
    final tempDir = await Directory.systemTemp.createTemp('pio_blob_test_');
    addTearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final crypto = CryptoService();
    final clock = _MutableClock(DateTime.utc(2026, 12, 19, 10, 0));
    final store = ImageBlobStore(
      baseDir: tempDir,
      db: db,
      crypto: crypto,
      clock: clock,
    );

    final bytesA = Uint8List.fromList(List.generate(512, (i) => i % 256));
    final hashA = (await crypto.sha256Bytes(bytesA))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();

    // Wrong hash rejected.
    expect(
      await store.storeVerifiedBlob(
        expectedHashHex: '0' * 64,
        bytes: bytesA,
      ),
      isNull,
    );

    // Valid hash accepted.
    final path = await store.storeVerifiedBlob(
      expectedHashHex: hashA,
      bytes: bytesA,
    );
    expect(path, isNotNull);
    expect(await store.readBlob(hashA), equals(bytesA));

    // Cap smaller than stored size triggers eviction.
    final evicted = await store.evictIfOverCap(capBytes: 100);
    expect(evicted, 1);
    expect(await store.readBlob(hashA), isNull);
  });

  test('BackgroundDutyCyclePolicy pauses on low battery & lengthens rest when idle (FR-14)', () async {
    final clock = _MutableClock(DateTime.utc(2026, 12, 19, 10, 0));
    final battery = _FakeBattery();
    final policy = BackgroundDutyCyclePolicy(
      clock: clock,
      batteryMonitor: battery,
    );

    expect((await policy.checkBatteryPause()).shouldPause, isFalse);

    battery.level = 14;
    expect((await policy.checkBatteryPause()).shouldPause, isTrue);

    battery.level = 50;
    battery.saver = true;
    expect((await policy.checkBatteryPause()).shouldPause, isTrue);

    policy.lastPeerFoundAtMs = clock.nowUtcMs();
    expect(policy.nextRestDuration(), AppConstants.bgRestDuration);

    clock.advance(const Duration(minutes: 31));
    expect(policy.nextRestDuration(), AppConstants.bgIdleRestDuration);

    expect(policy.shouldSendReminder(), isFalse); // initializes timer
    clock.advance(const Duration(days: 7));
    expect(policy.shouldSendReminder(), isTrue);
  });
}
