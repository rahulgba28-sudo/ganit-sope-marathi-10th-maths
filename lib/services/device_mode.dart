import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class DeviceMode {
  static const _channel = MethodChannel('in.ganitsope/teacher_voice');

  /// Build flavor passed via `--dart-define=APP_FLAVOR=mobile|tv`.
  static const String flavor = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'auto',
  );

  static bool isAndroidTv = false;

  static Future<void> detect() async {
    if (flavor == 'tv') {
      isAndroidTv = true;
      return;
    }
    if (flavor == 'mobile') {
      isAndroidTv = false;
      return;
    }
    try {
      final res = await _channel.invokeMethod<bool>('isTv');
      isAndroidTv = res == true;
    } catch (_) {
      isAndroidTv = false;
    }
  }

  /// Returns true for the dedicated TV APK (`APP_FLAVOR=tv`),
  /// false for the dedicated Mobile APK (`APP_FLAVOR=mobile`),
  /// or auto-detects in default dev builds.
  static bool useTvLayout(BuildContext context) {
    if (flavor == 'tv') return true;
    if (flavor == 'mobile') return false;
    final size = MediaQuery.sizeOf(context);
    return isAndroidTv || (size.width >= 820 && size.width > size.height * 1.15);
  }
}
