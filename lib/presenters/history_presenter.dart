import 'package:flutter/foundation.dart';
import '../models/food_item.dart';
import '../models/meal_entry.dart';
import '../services/storage_service.dart';

class HistoryPresenter extends ChangeNotifier {
  final StorageService _storage;
  List<MealHistoryEntry> _entries = [];
  bool _isLoading = true;

  HistoryPresenter(this._storage);

  List<MealHistoryEntry> get entries => List.unmodifiable(_entries);
  bool get isLoading => _isLoading;

  List<MealHistoryEntry> get todayEntries {
    final now = DateTime.now();
    return _entries
        .where((e) =>
            e.createdAt.year == now.year &&
            e.createdAt.month == now.month &&
            e.createdAt.day == now.day)
        .toList();
  }

  NutritionInfo get todayNutrition => todayEntries.fold(
        NutritionInfo.zero,
        (sum, entry) => sum + entry.totalNutrition,
      );

  Future<void> load({List<FoodItem> customFoods = const []}) async {
    _isLoading = true;
    notifyListeners();
    _entries = await _storage.loadHistory(customFoods: customFoods);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addEntry(MealHistoryEntry entry) async {
    _entries = [entry, ..._entries];
    await _storage.saveHistory(_entries);
    notifyListeners();
  }

  Future<void> removeEntry(String id) async {
    _entries = _entries.where((e) => e.id != id).toList();
    await _storage.saveHistory(_entries);
    notifyListeners();
  }
}
