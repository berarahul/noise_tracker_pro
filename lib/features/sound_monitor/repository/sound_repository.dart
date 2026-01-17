import 'dart:async';
import '../../../core/services/audio_service.dart';
import '../model/sound_data.dart';

/// Repository for handling sound data operations
class SoundRepository {
  final AudioService _audioService;

  SoundRepository({AudioService? audioService})
    : _audioService = audioService ?? AudioService();

  /// Get stream of sound data readings
  Stream<SoundData> getSoundDataStream(double threshold) {
    return _audioService.decibelStream.map((db) {
      return SoundData(
        decibel: db,
        timestamp: DateTime.now(),
        isAboveThreshold: db >= threshold,
      );
    });
  }

  /// Start audio monitoring
  Future<void> startMonitoring() async {
    _audioService.initialize();
    await _audioService.startListening();
  }

  /// Stop audio monitoring
  Future<void> stopMonitoring() async {
    await _audioService.stopListening();
  }

  /// Check if currently monitoring
  bool get isMonitoring => _audioService.isListening;
}
