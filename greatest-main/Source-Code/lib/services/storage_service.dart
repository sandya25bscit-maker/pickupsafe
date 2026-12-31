import '../models/calculation_entry.dart';

/// Local offline-first persistence service (stub).
/// Full SharedPreferences integration will be implemented in M2.
class StorageService {
  static const String entriesKey = 'saved_entries_v1';
  static const String themeModeKey = 'theme_mode';

  Future<List<CalculationEntry>> loadEntries() async {
    return [];
  }

  Future<void> saveEntries(List<CalculationEntry> entries) async {
    // Implemented in M2.
  }

  Future<void> clearEntries() async {
    // Implemented in M2.
  }
}
