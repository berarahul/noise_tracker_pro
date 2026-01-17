/// App-wide constants for Noise Alert Pro
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Noise Alert Pro';
  static const String appVersion = '1.0.0';

  // Default Values
  static const double defaultThreshold = 60.0; // dB
  static const double defaultCancellationTime = 2.0; // seconds
  static const bool defaultAlertEnabled = true;
  static const bool defaultDarkMode = false;

  // Decibel Limits
  static const double minDecibel = 0.0;
  static const double maxDecibel = 120.0;
  static const double minThreshold = 30.0;
  static const double maxThreshold = 100.0;

  // Cancellation Time Limits (seconds)
  static const double minCancellationTime = 0.5;
  static const double maxCancellationTime = 10.0;

  // Sound Level Zones (dB)
  static const double quietZone = 40.0;
  static const double moderateZone = 60.0;
  static const double loudZone = 80.0;

  // Storage Keys
  static const String keyThreshold = 'threshold';
  static const String keyCancellationTime = 'cancellation_time';
  static const String keyAlertEnabled = 'alert_enabled';
  static const String keyDarkMode = 'dark_mode';

  // Audio Sample Rate
  static const int sampleDurationMs = 100; // milliseconds
}
