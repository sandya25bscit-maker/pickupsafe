import 'package:flutter/foundation.dart';

import '../models/calculation_entry.dart';
import '../services/storage_service.dart';

/// Application state provider (stub).
/// Full state wiring will be implemented in M2.
class AppStateProvider extends ChangeNotifier {
  final StorageService _storageService;
  final List<CalculationEntry> _entries = [];

  AppStateProvider({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  List<CalculationEntry> get entries => List.unmodifiable(_entries);

  Future<void> init() async {
    final loaded = await _storageService.loadEntries();
    _entries
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }
}
