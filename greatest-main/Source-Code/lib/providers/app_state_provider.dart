import 'package:flutter/foundation.dart';

import '../models/calculation_entry.dart';
import '../services/storage_service.dart';

/// Offline-first application state provider managing saved calculation entries.
class AppStateProvider extends ChangeNotifier {
  final StorageService _storageService;
  final List<CalculationEntry> _entries = [];
  bool _isLoaded = false;

  AppStateProvider({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  List<CalculationEntry> get entries => List.unmodifiable(_entries);
  bool get isLoaded => _isLoaded;

  double get totalSavedValue =>
      _entries.fold(0.0, (sum, entry) => sum + entry.resultValue);

  CalculationEntry? get latestEntry =>
      _entries.isEmpty ? null : _entries.first;

  Future<void> init() async {
    final loaded = await _storageService.loadEntries();
    _entries
      ..clear()
      ..addAll(loaded);
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addEntry(CalculationEntry entry) async {
    _entries.insert(0, entry);
    await _storageService.saveEntries(_entries);
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _storageService.saveEntries(_entries);
    notifyListeners();
  }

  Future<void> clearEntries() async {
    _entries.clear();
    await _storageService.clearEntries();
    notifyListeners();
  }
}
