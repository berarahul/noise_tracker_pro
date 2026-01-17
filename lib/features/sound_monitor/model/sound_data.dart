/// Model representing a sound data reading
class SoundData {
  final double decibel;
  final DateTime timestamp;
  final bool isAboveThreshold;

  const SoundData({
    required this.decibel,
    required this.timestamp,
    this.isAboveThreshold = false,
  });

  SoundData copyWith({
    double? decibel,
    DateTime? timestamp,
    bool? isAboveThreshold,
  }) {
    return SoundData(
      decibel: decibel ?? this.decibel,
      timestamp: timestamp ?? this.timestamp,
      isAboveThreshold: isAboveThreshold ?? this.isAboveThreshold,
    );
  }

  @override
  String toString() {
    return 'SoundData(decibel: $decibel, timestamp: $timestamp, isAboveThreshold: $isAboveThreshold)';
  }
}
