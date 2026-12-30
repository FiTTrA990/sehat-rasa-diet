import 'package:flutter/foundation.dart';
import '../models/tracking_models.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';

class SettingsPresenter extends ChangeNotifier {
  final StorageService _storage;
  UserProfile _profile;
  List<WeightLogEntry> _weightLogs = [];
  ReminderSettings _reminders = const ReminderSettings();

  SettingsPresenter(this._storage, this._profile);

  UserProfile get profile => _profile;
  List<WeightLogEntry> get weightLogs => List.unmodifiable(_weightLogs);
  ReminderSettings get reminders => _reminders;

  Future<void> load() async {
    _weightLogs = await _storage.loadWeightLogs();
    if (_weightLogs.isEmpty) {
      _weightLogs = [
        WeightLogEntry(date: DateTime.now(), weightKg: _profile.weightKg),
      ];
      await _storage.saveWeightLogs(_weightLogs);
    }
    _reminders = await _storage.loadReminderSettings();
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile updated) async {
    final weightChanged = updated.weightKg != _profile.weightKg;
    _profile = updated;
    await _storage.saveProfile(updated);
    if (weightChanged) {
      await logWeight(updated.weightKg);
    } else {
      notifyListeners();
    }
  }

  Future<void> logWeight(double weightKg) async {
    _weightLogs = [
      ..._weightLogs,
      WeightLogEntry(date: DateTime.now(), weightKg: weightKg),
    ];
    await _storage.saveWeightLogs(_weightLogs);
    notifyListeners();
  }

  Future<void> updateReminders(ReminderSettings updated) async {
    _reminders = updated;
    await _storage.saveReminderSettings(updated);
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    await _storage.clearProfile();
  }
}
