import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'bmi_record.dart';

/// Saves BMI results on the device, newest first.
class HistoryStorage {
  static const _key = 'bmi_history';

  static Future<List<BMIRecord>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => BMIRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Corrupt data: start over rather than crash.
      return [];
    }
  }

  static Future<void> _save(List<BMIRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(records.map((r) => r.toJson()).toList()),
    );
  }

  static Future<void> add(BMIRecord record) async {
    final records = await load();
    records.insert(0, record);
    await _save(records);
  }

  static Future<void> replaceAll(List<BMIRecord> records) => _save(records);

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
