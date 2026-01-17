import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Service for persistent storage of user settings
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  /// Initialize the storage service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Get the decibel threshold setting
  double getThreshold() {
    return _prefs?.getDouble(AppConstants.keyThreshold) ??
        AppConstants.defaultThreshold;
  }

  /// Set the decibel threshold
  Future<bool> setThreshold(double value) async {
    return await _prefs?.setDouble(AppConstants.keyThreshold, value) ?? false;
  }

  /// Get the cancellation time window (seconds)
  double getCancellationTime() {
    return _prefs?.getDouble(AppConstants.keyCancellationTime) ??
        AppConstants.defaultCancellationTime;
  }

  /// Set the cancellation time window
  Future<bool> setCancellationTime(double value) async {
    return await _prefs?.setDouble(AppConstants.keyCancellationTime, value) ??
        false;
  }

  /// Get alert enabled setting
  bool getAlertEnabled() {
    return _prefs?.getBool(AppConstants.keyAlertEnabled) ??
        AppConstants.defaultAlertEnabled;
  }

  /// Set alert enabled
  Future<bool> setAlertEnabled(bool value) async {
    return await _prefs?.setBool(AppConstants.keyAlertEnabled, value) ?? false;
  }

  /// Get dark mode setting
  bool getDarkMode() {
    return _prefs?.getBool(AppConstants.keyDarkMode) ??
        AppConstants.defaultDarkMode;
  }

  /// Set dark mode
  Future<bool> setDarkMode(bool value) async {
    return await _prefs?.setBool(AppConstants.keyDarkMode, value) ?? false;
  }
}
