import 'package:flutter/material.dart';

class BonusTimerAnimation extends StatefulWidget {
  final int bonusSeconds;
  final VoidCallback onFinished;

  const BonusTimerAnimation({
    super.key,
    required this.bonusSeconds,
    required this.onFinished,
  });

  @override
  State<BonusTimerAnimation> createState() => _BonusTimerAnimationState();
}

class _BonusTimerAnimationState extends State<BonusTimerAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _scale;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 40),
    ]).animate(_controller);

    _scale = Tween<double>(begin: 0.5, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _slide = Tween<Offset>(begin: const Offset(0, 0), end: const Offset(0, -1.5)).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward().then((_) => widget.onFinished());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(
          scale: _scale,
          child: Transform.rotate(
            angle: -0.1, // Slight tilt for flair
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Glow effect
                Text(
                  '+${widget.bonusSeconds}s',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 6
                      ..color = Colors.amber.shade800,
                  ),
                ),
                // Main text
                Text(
                  '+${widget.bonusSeconds}s',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.yellowAccent,
                    shadows: [
                      Shadow(color: Colors.black26, offset: Offset(2, 2), blurRadius: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
