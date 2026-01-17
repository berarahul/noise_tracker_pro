import 'dart:async';
import 'package:noise_meter/noise_meter.dart';

/// Service for handling audio/microphone input and noise measurement
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  NoiseMeter? _noiseMeter;
  StreamSubscription<NoiseReading>? _noiseSubscription;

  final StreamController<double> _decibelController =
      StreamController<double>.broadcast();

  /// Stream of decibel readings
  Stream<double> get decibelStream => _decibelController.stream;

  bool _isListening = false;
  bool get isListening => _isListening;

  /// Initialize the noise meter
  void initialize() {
    _noiseMeter = NoiseMeter();
  }

  /// Start listening to microphone and streaming decibel values
  Future<void> startListening() async {
    if (_isListening) return;

    _noiseMeter ??= NoiseMeter();

    _noiseSubscription = _noiseMeter!.noise.listen(
      (NoiseReading reading) {
        // Get the mean decibel value
        double db = reading.meanDecibel;

        // Clamp to reasonable range
        if (db.isNaN || db.isInfinite) {
          db = 0;
        } else {
          db = db.clamp(0.0, 120.0);
        }

        _decibelController.add(db);
      },
      onError: (Object error) {
        _decibelController.addError(error);
      },
    );

    _isListening = true;
  }

  /// Stop listening to microphone
  Future<void> stopListening() async {
    await _noiseSubscription?.cancel();
    _noiseSubscription = null;
    _isListening = false;
  }

  /// Dispose resources
  Future<void> dispose() async {
    await stopListening();
    await _decibelController.close();
  }
}
