import 'package:flutter/material.dart';

class LevelProgressBar extends StatelessWidget {
  final int currentLevel;
  final int totalLevels;
  final double width;
  final Color baseColor;
  final Color progressColor;

  const LevelProgressBar({
    super.key,
    required this.currentLevel,
    this.totalLevels = 10,
    this.width = 200,
    this.baseColor = const Color(0xFFE0E0E0),
    this.progressColor = Colors.greenAccent,
  });

  @override
  Widget build(BuildContext context) {
    double progress = (currentLevel / totalLevels).clamp(0.0, 1.0);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: width,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NIVEL $currentLevel',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              Text(
                'META: $totalLevels',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            // Background track
            Container(
              height: 20,
              width: width,
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
            // Progress fill
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOutExpo,
              height: 20,
              width: width * progress,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    progressColor,
                    progressColor.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
              ),
            ),
            // Shiny highlight
            Positioned(
              top: 3,
              left: 5,
              child: Container(
                height: 4,
                width: (width * progress) - 10 > 0 ? (width * progress) - 10 : 0,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Star Indicator at the end of progress
            if (progress > 0)
              Positioned(
                left: (width * progress) - 15,
                top: -2,
                child: const Icon(
                  Icons.stars_rounded,
                  color: Colors.orangeAccent,
                  size: 24,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
