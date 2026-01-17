import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Animated sound level indicator with vertical bars
class SoundLevelIndicator extends StatelessWidget {
  final List<double> decibelHistory;
  final double threshold;
  final double height;

  const SoundLevelIndicator({
    super.key,
    required this.decibelHistory,
    required this.threshold,
    this.height = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(
          decibelHistory.isEmpty ? 30 : decibelHistory.length.clamp(0, 30),
          (index) {
            final db = decibelHistory.isEmpty
                ? 0.0
                : decibelHistory[(decibelHistory.length - 30 + index).clamp(
                    0,
                    decibelHistory.length - 1,
                  )];
            final normalizedHeight = (db / 120).clamp(0.0, 1.0);
            final color = AppTheme.getDecibelColor(db);

            return AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: 6,
              height: (normalizedHeight * height).clamp(4.0, height),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 4,
                    spreadRadius: 0,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
