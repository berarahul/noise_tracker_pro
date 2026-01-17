import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

/// Service for playing alert sounds
class AlertService {
  static final AlertService _instance = AlertService._internal();
  factory AlertService() => _instance;
  AlertService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Timer? _beepTimer;

  bool get isPlaying => _isPlaying;

  /// Initialize the alert service
  Future<void> initialize() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.stop);
  }

  /// Start continuous alert beep
  Future<void> startAlert() async {
    if (_isPlaying) return;

    _isPlaying = true;

    // Play beep sound repeatedly
    _beepTimer = Timer.periodic(const Duration(milliseconds: 500), (_) async {
      if (_isPlaying) {
        await _playBeep();
      }
    });

    // Play first beep immediately
    await _playBeep();
  }

  /// Play a single beep
  Future<void> _playBeep() async {
    try {
      // Using a simple beep tone
      await _audioPlayer.play(AssetSource('sounds/beep.mp3'), volume: 1.0);
    } catch (e) {
      // If asset not found, use a system-generated tone
      // For now, we'll just log and continue
      // In production, ensure the asset exists
    }
  }

  /// Stop the alert
  Future<void> stopAlert() async {
    _isPlaying = false;
    _beepTimer?.cancel();
    _beepTimer = null;
    await _audioPlayer.stop();
  }

  /// Dispose resources
  Future<void> dispose() async {
    await stopAlert();
    await _audioPlayer.dispose();
  }
}
