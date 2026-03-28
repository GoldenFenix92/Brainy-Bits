import 'package:flutter/material.dart';
import 'bonus_timer_animation.dart';
import 'life_display.dart';
import 'level_progress_bar.dart';

class GameTopBar extends StatelessWidget {
  final int timeLeft;
  final int bonusSeconds;
  final Key? bonusTriggerKey;
  final num lives;
  final int maxLives;
  final int score;
  final Color? timeColor;
  final bool hasTimer;
  final int? currentLevel;
  final int totalLevels;

  const GameTopBar({
    super.key,
    required this.timeLeft,
    this.bonusSeconds = 0,
    this.bonusTriggerKey,
    required this.lives,
    this.maxLives = 5,
    required this.score,
    this.timeColor,
    this.hasTimer = true,
    this.currentLevel,
    this.totalLevels = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: Timer and Lives
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    hasTimer ? 'RELOJ' : 'ALMA',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (hasTimer)
                        Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: (timeColor ?? (timeLeft < 10 ? Colors.red : Colors.blue.shade50)).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '0:${timeLeft.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: timeColor ?? (timeLeft < 10 ? Colors.red : Colors.blue.shade800),
                                ),
                              ),
                            ),
                            if (bonusTriggerKey != null) 
                              Positioned(
                                top: -10,
                                key: bonusTriggerKey,
                                child: BonusTimerAnimation(
                                  bonusSeconds: bonusSeconds,
                                  onFinished: () {}, // Noop, handled by rebuilds
                                ),
                              ),
                          ],
                        ),
                      if (hasTimer) const SizedBox(width: 8),
                      LifeDisplay(lives: lives, maxLives: maxLives),
                    ],
                  ),
                ],
              ),

              // Right: Score
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'LOGROS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.stars_rounded, color: Colors.amber, size: 24),
                        const SizedBox(width: 4),
                        Text(
                          '$score',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Center/Bottom: Progress Bar (Optional)
          if (currentLevel != null) ...[
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                return LevelProgressBar(
                  currentLevel: currentLevel!,
                  totalLevels: totalLevels,
                  width: constraints.maxWidth, // Usa todo el ancho disponible
                );
              }
            ),
          ],
        ],
      ),
    );
  }
}
