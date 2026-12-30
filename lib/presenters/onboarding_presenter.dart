import 'package:flutter/foundation.dart';
import '../models/tracking_models.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';

class OnboardingPresenter extends ChangeNotifier {
  final StorageService _storage;

  OnboardingPresenter(this._storage);

  int _step = 0; // 0: Gender, 1: Weight, 2: Height, 3: Age
  Gender? _selectedGender;
  double _weightKg = 65;
  double _heightCm = 165;
  int _ageYears = 25;
  String? _errorMessage;

  int get step => _step;
  Gender? get selectedGender => _selectedGender;
  double get weightKg => _weightKg;
  double get heightCm => _heightCm;
  int get ageYears => _ageYears;
  String? get errorMessage => _errorMessage;

  void selectGender(Gender gender) {
    _selectedGender = gender;
    _errorMessage = null;
    notifyListeners();
  }

  void setWeight(double weight) {
    _weightKg = weight;
    _errorMessage = null;
    notifyListeners();
  }

  void setHeight(double height) {
    _heightCm = height;
    _errorMessage = null;
    notifyListeners();
  }

  void setAge(int age) {
    _ageYears = age;
    _errorMessage = null;
    notifyListeners();
  }

  bool nextStep() {
    if (_step == 0 && _selectedGender == null) {
      _errorMessage = 'Pilih gender terlebih dahulu (Laki-laki atau Perempuan).';
      notifyListeners();
      return false;
    }
    if (_step == 1 && (_weightKg < 25 || _weightKg > 250)) {
      _errorMessage = 'Masukkan berat badan yang valid (25 - 250 kg).';
      notifyListeners();
      return false;
    }
    if (_step == 2 && (_heightCm < 100 || _heightCm > 240)) {
      _errorMessage = 'Masukkan tinggi badan yang valid (100 - 240 cm).';
      notifyListeners();
      return false;
    }
    if (_step < 3) {
      _step++;
      _errorMessage = null;
      notifyListeners();
    }
    return true;
  }

  void previousStep() {
    if (_step > 0) {
      _step--;
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<UserProfile?> submit() async {
    if (_selectedGender == null) {
      _errorMessage = 'Gender belum dipilih.';
      notifyListeners();
      return null;
    }
    if (_ageYears < 10 || _ageYears > 100) {
      _errorMessage = 'Masukkan usia yang valid (10 - 100 tahun).';
      notifyListeners();
      return null;
    }

    final profile = UserProfile(
      gender: _selectedGender!,
      weightKg: _weightKg,
      heightCm: _heightCm,
      ageYears: _ageYears,
    );
    await _storage.saveProfile(profile);
    final existingLogs = await _storage.loadWeightLogs();
    if (existingLogs.isEmpty) {
      await _storage.saveWeightLogs([
        WeightLogEntry(date: DateTime.now(), weightKg: _weightKg),
      ]);
    }
    return profile;
  }
}
