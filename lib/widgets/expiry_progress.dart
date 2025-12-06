import 'package:flutter/material.dart';
import 'dart:math' as math;

class ExpiryProgress extends StatelessWidget {
  final int daysLeft;
  final int totalDays;
  final double size;

  const ExpiryProgress({
    super.key,
    required this.daysLeft,
    required this.totalDays,
    this.size = 60,
  });

  Color get _progressColor {
    final percentage = (daysLeft / totalDays) * 100;
    if (percentage > 50) return const Color(0xFF10B981);
    if (percentage > 25) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    final progress = totalDays > 0
        ? (daysLeft / totalDays).clamp(0.0, 1.0)
        : 0.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 4,
              backgroundColor: _progressColor.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(_progressColor),
            ),
          ),
          Text(
            daysLeft.toString(),
            style: TextStyle(
              fontSize: size * 0.3,
              fontWeight: FontWeight.bold,
              color: _progressColor,
            ),
          ),
        ],
      ),
    );
  }
}
