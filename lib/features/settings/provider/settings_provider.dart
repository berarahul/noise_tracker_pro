import 'package:flutter/foundation.dart';
import '../../../core/constants/app_constants.dart';
import '../model/user_settings.dart';
import '../repository/settings_repository.dart';

/// Provider for managing user settings
class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository;
  late UserSettings _settings;

  SettingsProvider({SettingsRepository? repository})
    : _repository = repository ?? SettingsRepository() {
    _settings = const UserSettings();
  }

  // Getters
  double get threshold => _settings.threshold;
  double get cancellationTime => _settings.cancellationTime;
  bool get alertEnabled => _settings.alertEnabled;
  bool get darkMode => _settings.darkMode;
  UserSettings get settings => _settings;

  /// Load settings from storage
  void loadSettings() {
    _settings = _repository.loadSettings();
    notifyListeners();
  }

  /// Update threshold value
  Future<void> setThreshold(double value) async {
    final clampedValue = value.clamp(
      AppConstants.minThreshold,
      AppConstants.maxThreshold,
    );
    _settings = _settings.copyWith(threshold: clampedValue);
    await _repository.saveThreshold(clampedValue);
    notifyListeners();
  }

  /// Update cancellation time
  Future<void> setCancellationTime(double value) async {
    final clampedValue = value.clamp(
      AppConstants.minCancellationTime,
      AppConstants.maxCancellationTime,
    );
    _settings = _settings.copyWith(cancellationTime: clampedValue);
    await _repository.saveCancellationTime(clampedValue);
    notifyListeners();
  }

  /// Toggle alert enabled
  Future<void> setAlertEnabled(bool value) async {
    _settings = _settings.copyWith(alertEnabled: value);
    await _repository.saveAlertEnabled(value);
    notifyListeners();
  }

  /// Toggle dark mode
  Future<void> setDarkMode(bool value) async {
    _settings = _settings.copyWith(darkMode: value);
    await _repository.saveDarkMode(value);
    notifyListeners();
  }
}
