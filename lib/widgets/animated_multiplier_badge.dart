import 'package:flutter/material.dart';

class AnimatedMultiplierBadge extends StatelessWidget {
  final int multiplier;
  final AnimationController controller;

  const AnimatedMultiplierBadge({super.key, required this.multiplier, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double scale = 1.0;
        double compression = 1.0;
        
        if (multiplier == 3) {
           scale = 1.0 + (controller.value * 0.2);
           compression = 1.0 - (controller.value * 0.1);
        } else if (multiplier == 4) {
           scale = 1.1 + (controller.value * 0.3);
           compression = 0.9 + (controller.value * 0.2);
        } else if (multiplier >= 5) {
           scale = 1.2 + (controller.value * 0.5);
           compression = 0.8 + (controller.value * 0.4);
        }

        Color color;
        if (multiplier >= 4) {
          color = HSVColor.fromAHSV(1.0, (controller.value * 360), 0.8, 0.9).toColor();
        } else {
          color = multiplier == 1 ? Colors.grey : (multiplier == 2 ? Colors.blue : Colors.green);
        }

        return Transform.scale(
          scale: scale,
          child: Transform.scale(
            scaleY: compression,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(20),
                boxShadow: multiplier >= 3 ? [
                  BoxShadow(color: color.withAlpha(150), blurRadius: 10, spreadRadius: 2)
                ] : null,
              ),
              child: Text(
                'x$multiplier',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ),
        );
      },
    );
  }
}
