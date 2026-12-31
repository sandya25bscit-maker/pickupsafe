import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/calculation_entry.dart';

/// Local offline-first persistence service backed by SharedPreferences.
class StorageService {
  static const String entriesKey = 'saved_entries_v1';
  static const String themeModeKey = 'theme_mode';

  Future<List<CalculationEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(entriesKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CalculationEntry.fromMap)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEntries(List<CalculationEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(entries.map((e) => e.toMap()).toList());
    await prefs.setString(entriesKey, encoded);
  }

  Future<void> clearEntries() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(entriesKey);
  }

  Future<String?> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(themeModeKey);
  }

  Future<void> saveThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(themeModeKey, mode);
  }
}
