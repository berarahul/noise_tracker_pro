/// Utility helper functions for the app

class Helpers {
  Helpers._();

  /// Format decibel value with one decimal place
  static String formatDecibel(double db) {
    return '${db.toStringAsFixed(1)} dB';
  }

  /// Format decibel value as integer
  static String formatDecibelInt(double db) {
    return '${db.round()} dB';
  }

  /// Format duration in seconds to readable string
  static String formatDuration(double seconds) {
    if (seconds < 1) {
      return '${(seconds * 1000).round()} ms';
    }
    return '${seconds.toStringAsFixed(1)} s';
  }

  /// Get description for sound level
  static String getSoundLevelDescription(double db) {
    if (db < 20) return 'Almost Silent';
    if (db < 40) return 'Quiet';
    if (db < 60) return 'Moderate';
    if (db < 80) return 'Loud';
    if (db < 100) return 'Very Loud';
    return 'Extremely Loud';
  }

  /// Get example for sound level
  static String getSoundLevelExample(double db) {
    if (db < 20) return 'Whisper, rustling leaves';
    if (db < 40) return 'Library, quiet room';
    if (db < 60) return 'Normal conversation';
    if (db < 80) return 'Busy traffic, vacuum cleaner';
    if (db < 100) return 'Motorcycle, power tools';
    return 'Concerts, jet engine';
  }

  /// Check if sound is harmful
  static bool isHarmfulLevel(double db) {
    return db >= 85; // Prolonged exposure above 85 dB can cause hearing damage
  }
}
