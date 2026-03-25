import 'package:flutter/material.dart';
import 'heart_widget.dart';

class LifeDisplay extends StatefulWidget {
  final int lives;
  final int maxLives;

  const LifeDisplay({super.key, required this.lives, this.maxLives = 5});

  @override
  State<LifeDisplay> createState() => _LifeDisplayState();
}

class _LifeDisplayState extends State<LifeDisplay> {
  late int _oldLives;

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
        bool isAlive = index < widget.lives;
        bool wasAlive = index < _oldLives;
        
        return HeartWidget(
          isAlive: isAlive,
          wasAlive: wasAlive,
        );
      }),
    );
  }
}
