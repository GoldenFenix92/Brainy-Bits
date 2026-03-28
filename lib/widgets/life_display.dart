import 'package:flutter/material.dart';
import 'heart_widget.dart';

class LifeDisplay extends StatefulWidget {
  final num lives;
  final int maxLives;

  const LifeDisplay({super.key, required this.lives, this.maxLives = 5});

  @override
  State<LifeDisplay> createState() => _LifeDisplayState();
}

class _LifeDisplayState extends State<LifeDisplay> {
  late num _oldLives;

  @override
  void initState() {
    super.initState();
    _oldLives = widget.lives;
  }

  @override
  void didUpdateWidget(LifeDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lives != widget.lives) {
      _oldLives = oldWidget.lives;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.maxLives, (index) {
        double fill = 0.0;
        if (widget.lives >= index + 1) {
          fill = 1.0;
        } else if (widget.lives > index) {
          fill = 0.5;
        }

        double oldFill = 0.0;
        if (_oldLives >= index + 1) {
          oldFill = 1.0;
        } else if (_oldLives > index) {
          oldFill = 0.5;
        }

        return HeartWidget(
          fill: fill,
          oldFill: oldFill,
        );
      }),
    );
  }
}
