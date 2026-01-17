import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Circular gauge widget displaying current decibel level
class DecibelGaugeWidget extends StatelessWidget {
  final double currentDecibel;
  final double threshold;
  final double size;

  const DecibelGaugeWidget({
    super.key,
    required this.currentDecibel,
    required this.threshold,
    this.size = 280,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getThresholdColor(currentDecibel, threshold);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GaugePainter(
          currentDecibel: currentDecibel,
          threshold: threshold,
          color: color,
          isDark: isDark,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currentDecibel.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                'dB',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: color.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getSoundLevel(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getSoundLevel() {
    if (currentDecibel < 40) return 'Quiet';
    if (currentDecibel < 60) return 'Moderate';
    if (currentDecibel < 80) return 'Loud';
    return 'Very Loud';
  }
}

class _GaugePainter extends CustomPainter {
  final double currentDecibel;
  final double threshold;
  final Color color;
  final bool isDark;

  _GaugePainter({
    required this.currentDecibel,
    required this.threshold,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;

    // Draw background arc
    final bgPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.1)
      ..strokeWidth = 20
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.75,
      math.pi * 1.5,
      false,
      bgPaint,
    );

    // Draw progress arc
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: math.pi * 0.75,
        endAngle: math.pi * 2.25,
        colors: [
          AppTheme.quietColor,
          AppTheme.moderateColor,
          AppTheme.loudColor,
          AppTheme.dangerColor,
        ],
        stops: const [0.0, 0.33, 0.66, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = 20
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final progress = (currentDecibel / 120).clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.75,
      math.pi * 1.5 * progress,
      false,
      progressPaint,
    );

    // Draw threshold marker
    final thresholdAngle = math.pi * 0.75 + (threshold / 120) * math.pi * 1.5;
    final markerStart = Offset(
      center.dx + (radius - 15) * math.cos(thresholdAngle),
      center.dy + (radius - 15) * math.sin(thresholdAngle),
    );
    final markerEnd = Offset(
      center.dx + (radius + 15) * math.cos(thresholdAngle),
      center.dy + (radius + 15) * math.sin(thresholdAngle),
    );

    final thresholdPaint = Paint()
      ..color = AppTheme.dangerColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(markerStart, markerEnd, thresholdPaint);

    // Draw tick marks
    final tickPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.3)
      ..strokeWidth = 2;

    for (int i = 0; i <= 12; i++) {
      final angle = math.pi * 0.75 + (i / 12) * math.pi * 1.5;
      final tickStart = Offset(
        center.dx + (radius - 30) * math.cos(angle),
        center.dy + (radius - 30) * math.sin(angle),
      );
      final tickEnd = Offset(
        center.dx + (radius - 35) * math.cos(angle),
        center.dy + (radius - 35) * math.sin(angle),
      );
      canvas.drawLine(tickStart, tickEnd, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.currentDecibel != currentDecibel ||
        oldDelegate.threshold != threshold ||
        oldDelegate.color != color;
  }
}
