import 'package:flutter/services.dart';

class TeacherVoice {
  static const _channel = MethodChannel('in.ganitsope/teacher_voice');

  static void setSpeakingListener(void Function(bool speaking) onChanged) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSpeakState') {
        final speaking = call.arguments == true;
        onChanged(speaking);
      }
    });
  }

  static Future<void> speak(String text) async {
    try {
      await _channel.invokeMethod<bool>('speak', {'text': text});
    } catch (_) {}
  }

  static Future<void> stop() async {
    try {
      await _channel.invokeMethod<bool>('stop');
    } catch (_) {}
  }

  static Future<String?> listenMarathi() async {
    try {
      return await _channel.invokeMethod<String>('listen');
    } catch (_) {
      return null;
    }
  }
}
