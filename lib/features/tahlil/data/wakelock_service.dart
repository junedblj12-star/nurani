import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Kontrak wakelock agar mode baca bersama Tahlil menjaga layar tetap nyala
/// sekaligus mudah diuji tanpa plugin platform.
abstract class WakelockService {
  Future<void> setEnabled(bool enabled);
}

class PlatformWakelockService implements WakelockService {
  const PlatformWakelockService();

  @override
  Future<void> setEnabled(bool enabled) async {
    try {
      if (enabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } on MissingPluginException {
      // Aman di lingkungan uji headless.
    }
  }
}
