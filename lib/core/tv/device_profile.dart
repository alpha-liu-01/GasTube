import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What kind of Android device the app runs on.
///
/// Android TV and Fire TV devices have no touch screen and are driven with a
/// D-pad remote. Many of them also have little RAM and a weak GPU (the Fire TV
/// Stick HD has 1 GB RAM and a 32-bit CPU), so they get lighter rendering.
class DeviceProfile {
  DeviceProfile._();

  static const MethodChannel _channel =
      MethodChannel('lol.alphaliu01.gastube/device');

  /// Android TV, Google TV or Fire TV (leanback / television UI mode).
  static bool isTv = false;

  /// Device reports itself as low-RAM or has less than ~2 GB of memory.
  static bool isLowRam = false;

  /// Skip decorative animations and keep caches small.
  static bool get reduceEffects => isTv || isLowRam;

  static Future<void> load() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final profile =
          await _channel.invokeMapMethod<String, dynamic>('getProfile');
      if (profile == null) return;
      isTv = profile['isTv'] as bool? ?? false;
      isLowRam = profile['isLowRam'] as bool? ?? false;
      debugPrint('gastube: device profile tv=$isTv lowRam=$isLowRam '
          'totalMemMb=${profile['totalMemMb']}');
    } catch (error) {
      debugPrint('gastube: device profile unavailable error=$error');
    }
  }
}
