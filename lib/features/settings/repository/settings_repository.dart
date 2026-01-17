import '../../../core/services/storage_service.dart';
import '../model/user_settings.dart';

/// Repository for managing user settings persistence
class SettingsRepository {
  final StorageService _storageService;

  SettingsRepository({StorageService? storageService})
    : _storageService = storageService ?? StorageService();

  /// Load settings from storage
  UserSettings loadSettings() {
    return UserSettings(
      threshold: _storageService.getThreshold(),
      cancellationTime: _storageService.getCancellationTime(),
      alertEnabled: _storageService.getAlertEnabled(),
      darkMode: _storageService.getDarkMode(),
    );
  }

  /// Save threshold setting
  Future<void> saveThreshold(double value) async {
    await _storageService.setThreshold(value);
  }

  /// Save cancellation time setting
  Future<void> saveCancellationTime(double value) async {
    await _storageService.setCancellationTime(value);
  }

  /// Save alert enabled setting
  Future<void> saveAlertEnabled(bool value) async {
    await _storageService.setAlertEnabled(value);
  }

  /// Save dark mode setting
  Future<void> saveDarkMode(bool value) async {
    await _storageService.setDarkMode(value);
  }
}
