import 'dart:convert';
import 'package:flutter/services.dart';

class ProgressStore {
  static const _channel = MethodChannel('in.ganitsope/prefs');
  static const _key = 'ganit_sope_progress_v1';

  int xp = 0;
  Set<String> completed = <String>{};
  Map<String, int> quizScores = <String, int>{};

  Future<void> load() async {
    try {
      final raw = await _channel.invokeMethod<String>('getString', {'key': _key});
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      xp = (map['xp'] as num?)?.toInt() ?? 0;
      completed = ((map['completed'] as List<dynamic>?) ?? [])
          .map((e) => e as String)
          .toSet();
      final qs = (map['quizScores'] as Map<String, dynamic>?) ?? {};
      quizScores = qs.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      // Gracefully keep in-memory state if platform channel unavailable (e.g., tests).
    }
  }

  Future<void> save() async {
    try {
      final payload = jsonEncode({
        'xp': xp,
        'completed': completed.toList(),
        'quizScores': quizScores,
      });
      await _channel.invokeMethod<bool>('setString', {
        'key': _key,
        'value': payload,
      });
    } catch (_) {}
  }

  Future<void> addXp(int points) async {
    xp += points;
    await save();
  }

  Future<void> markChapterCompleted(String chapterId, {int? scorePct}) async {
    if (scorePct != null) {
      final prev = quizScores[chapterId] ?? 0;
      if (scorePct > prev) quizScores[chapterId] = scorePct;
    }
    if (!completed.contains(chapterId)) {
      completed.add(chapterId);
      xp += 25;
    }
    await save();
  }

  Future<void> toggleChapterCompleted(String chapterId) async {
    if (completed.contains(chapterId)) {
      completed.remove(chapterId);
    } else {
      completed.add(chapterId);
      xp += 25;
    }
    await save();
  }

  Future<void> resetAll() async {
    xp = 0;
    completed.clear();
    quizScores.clear();
    await save();
  }
}
