import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import '../../../core/services/alert_service.dart';
import '../model/sound_data.dart';
import '../repository/sound_repository.dart';

/// Provider for sound monitoring with smart noise filtering
class SoundMonitorProvider extends ChangeNotifier {
  final SoundRepository _repository;
  final AlertService _alertService;

  SoundMonitorProvider({
    SoundRepository? repository,
    AlertService? alertService,
  }) : _repository = repository ?? SoundRepository(),
       _alertService = alertService ?? AlertService();

  // State
  bool _isMonitoring = false;
  double _currentDecibel = 0.0;
  bool _isAlertTriggered = false;
  DateTime? _aboveThresholdStartTime;
  StreamSubscription<SoundData>? _soundSubscription;

  // Settings from SettingsProvider (injected at runtime)
  double _threshold = 60.0;
  double _cancellationTime = 2.0;
  bool _alertEnabled = true;

  // History for waveform display (last 50 readings)
  final Queue<double> _decibelHistory = Queue<double>();
  static const int _maxHistoryLength = 50;

  // Getters
  bool get isMonitoring => _isMonitoring;
  double get currentDecibel => _currentDecibel;
  bool get isAlertTriggered => _isAlertTriggered;
  double get threshold => _threshold;
  double get cancellationTime => _cancellationTime;
  bool get alertEnabled => _alertEnabled;
  List<double> get decibelHistory => _decibelHistory.toList();

  /// Update settings from SettingsProvider
  void updateSettings({
    required double threshold,
    required double cancellationTime,
    required bool alertEnabled,
  }) {
    _threshold = threshold;
    _cancellationTime = cancellationTime;
    _alertEnabled = alertEnabled;
    notifyListeners();
  }

  /// Start monitoring ambient sound
  Future<void> startMonitoring() async {
    if (_isMonitoring) return;

    await _repository.startMonitoring();
    await _alertService.initialize();

    _soundSubscription = _repository
        .getSoundDataStream(_threshold)
        .listen(
          _onSoundData,
          onError: (error) {
            debugPrint('Sound monitoring error: $error');
          },
        );

    _isMonitoring = true;
    notifyListeners();
  }

  /// Stop monitoring
  Future<void> stopMonitoring() async {
    await _soundSubscription?.cancel();
    _soundSubscription = null;
    await _repository.stopMonitoring();
    await _stopAlertIfNeeded();

    _isMonitoring = false;
    _aboveThresholdStartTime = null;
    notifyListeners();
  }

  /// Handle incoming sound data with smart filtering
  void _onSoundData(SoundData data) {
    _currentDecibel = data.decibel;

    // Update history
    _decibelHistory.addLast(data.decibel);
    if (_decibelHistory.length > _maxHistoryLength) {
      _decibelHistory.removeFirst();
    }

    // Smart noise filtering logic
    if (data.decibel >= _threshold) {
      if (_aboveThresholdStartTime == null) {
        // Sound just went above threshold - start timing
        _aboveThresholdStartTime = DateTime.now();
      } else {
        // Check if sustained above threshold for cancellation time
        final duration = DateTime.now().difference(_aboveThresholdStartTime!);
        if (duration.inMilliseconds >= (_cancellationTime * 1000)) {
          // Sustained noise - trigger alert
          _triggerAlert();
        }
      }
    } else {
      // Sound dropped below threshold - reset timer and stop alert
      _aboveThresholdStartTime = null;
      _stopAlertIfNeeded();
    }

    notifyListeners();
  }

  /// Trigger the alert
  Future<void> _triggerAlert() async {
    if (!_alertEnabled || _isAlertTriggered) return;

    _isAlertTriggered = true;
    await _alertService.startAlert();
    notifyListeners();
  }

  /// Stop alert if currently playing
  Future<void> _stopAlertIfNeeded() async {
    if (!_isAlertTriggered) return;

    _isAlertTriggered = false;
    await _alertService.stopAlert();
    notifyListeners();
  }

  /// Get time remaining before alert triggers (in seconds)
  double? get timeUntilAlert {
    if (_aboveThresholdStartTime == null || _currentDecibel < _threshold) {
      return null;
    }

    final elapsed =
        DateTime.now().difference(_aboveThresholdStartTime!).inMilliseconds /
        1000;
    final remaining = _cancellationTime - elapsed;
    return remaining > 0 ? remaining : 0;
  }

  /// Check if sound is currently above threshold
  bool get isAboveThreshold => _currentDecibel >= _threshold;

  @override
  void dispose() {
    stopMonitoring();
    super.dispose();
  }
}
