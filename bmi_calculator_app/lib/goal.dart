import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A target weight the user wants to reach.
class WeightGoal {
  final double targetKg;
  final double startKg;
  final DateTime createdAt;

  const WeightGoal({
    required this.targetKg,
    required this.startKg,
    required this.createdAt,
  });

  bool get isLoss => targetKg < startKg;

  /// Progress from start to target, 0.0 to 1.0. Works for losing and gaining.
  double progress(double currentKg) {
    final total = startKg - targetKg;
    if (total == 0) return 1;
    return ((startKg - currentKg) / total).clamp(0.0, 1.0);
  }

  /// Kilograms still to go (0 once the goal is reached or passed).
  double remainingKg(double currentKg) {
    final left = isLoss ? currentKg - targetKg : targetKg - currentKg;
    return left < 0 ? 0 : left;
  }

  /// Within 0.1 kg of the target counts as reached.
  bool isReached(double currentKg) => remainingKg(currentKg) < 0.1;

  Map<String, dynamic> toJson() => {
        'targetKg': targetKg,
        'startKg': startKg,
        'createdAt': createdAt.toIso8601String(),
      };

  factory WeightGoal.fromJson(Map<String, dynamic> json) => WeightGoal(
        targetKg: (json['targetKg'] as num).toDouble(),
        startKg: (json['startKg'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Saves the weight goal on the device.
class GoalStorage {
  static const _key = 'weight_goal';

  static Future<WeightGoal?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return WeightGoal.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(WeightGoal goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(goal.toJson()));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
