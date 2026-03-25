import 'package:flutter/material.dart';

class FailureFlash extends StatefulWidget {
  const FailureFlash({super.key});

  @override
  State<FailureFlash> createState() => _FailureFlashState();
}

class _FailureFlashState extends State<FailureFlash>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _animation = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward().then((_) => _controller.reverse());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: FadeTransition(
        opacity: _animation,
        child: Container(
          color: Colors.red.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}
