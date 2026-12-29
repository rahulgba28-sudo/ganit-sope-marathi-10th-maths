import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class DeviceMode {
  static const _channel = MethodChannel('in.ganitsope/teacher_voice');
  static bool isAndroidTv = false;

  static Future<void> detect() async {
    try {
      final res = await _channel.invokeMethod<bool>('isTv');
      isAndroidTv = res == true;
    } catch (_) {
      isAndroidTv = false;
    }
  }

  /// Returns true when running on Android TV OR a wide landscape screen (>= 820dp).
  static bool useTvLayout(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return isAndroidTv || (size.width >= 820 && size.width > size.height * 1.15);
  }
}
