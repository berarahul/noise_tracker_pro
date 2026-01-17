import '../../../core/constants/app_constants.dart';

/// Model representing user settings
class UserSettings {
  final double threshold;
  final double cancellationTime;
  final bool alertEnabled;
  final bool darkMode;

  const UserSettings({
    this.threshold = AppConstants.defaultThreshold,
    this.cancellationTime = AppConstants.defaultCancellationTime,
    this.alertEnabled = AppConstants.defaultAlertEnabled,
    this.darkMode = AppConstants.defaultDarkMode,
  });

  UserSettings copyWith({
    double? threshold,
    double? cancellationTime,
    bool? alertEnabled,
    bool? darkMode,
  }) {
    return UserSettings(
      threshold: threshold ?? this.threshold,
      cancellationTime: cancellationTime ?? this.cancellationTime,
      alertEnabled: alertEnabled ?? this.alertEnabled,
      darkMode: darkMode ?? this.darkMode,
    );
  }

  @override
  String toString() {
    return 'UserSettings(threshold: $threshold, cancellationTime: $cancellationTime, alertEnabled: $alertEnabled, darkMode: $darkMode)';
  }
}
