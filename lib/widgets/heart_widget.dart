import 'package:flutter/material.dart';
import 'dart:math' as math;

class HeartWidget extends StatefulWidget {
  final double fill; // 1.0 = full, 0.5 = half, 0.0 = broken
  final double oldFill;

  const HeartWidget({super.key, required this.fill, required this.oldFill});

  @override
  State<HeartWidget> createState() => _HeartWidgetState();
}

class _HeartWidgetState extends State<HeartWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isBreaking = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    if (widget.oldFill > widget.fill) {
      _startBreaking();
    }
  }

  @override
  void didUpdateWidget(HeartWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fill > widget.fill) {
      _startBreaking();
    } else if (widget.fill > oldWidget.fill) {
      setState(() {
        _isBreaking = false;
        _controller.reset();
      });
    }
  }

  void _startBreaking() {
    setState(() => _isBreaking = true);
    _controller.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() => _isBreaking = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.fill == 1.0 && !_isBreaking) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 2),
        child: Icon(Icons.favorite, color: Colors.red, size: 28),
      );
    }

    if (widget.fill == 0.5 && !_isBreaking) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.favorite_border, color: Colors.grey.shade400, size: 28),
              ClipRect(
                clipper: _HalfClipper(isLeft: true),
                child: const Icon(Icons.favorite, color: Colors.red, size: 28),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.fill == 0.0 && !_isBreaking) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Icon(Icons.favorite_border, color: Colors.grey.shade400, size: 28),
      );
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        double offset = _animation.value * 15;
        double angle = _animation.value * math.pi / 6;
        double opacity = 1.0 - _animation.value;

        return SizedBox(
          width: 32,
          height: 32,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Background outline
              Opacity(
                opacity: _animation.value,
                child: Icon(Icons.favorite_border, color: Colors.grey.shade400, size: 28),
              ),
              // Left half logic
              if (widget.oldFill > 0)
                widget.fill == 0.5
                    ? ClipRect(
                        clipper: _HalfClipper(isLeft: true),
                        child: const Icon(Icons.favorite, color: Colors.red, size: 28),
                      )
                    : Positioned(
                        left: -offset,
                        top: offset * 0.5,
                        child: Transform.rotate(
                          angle: -angle,
                          child: Opacity(
                            opacity: opacity,
                            child: ClipRect(
                              clipper: _HalfClipper(isLeft: true),
                              child: const Icon(Icons.favorite, color: Colors.red, size: 28),
                            ),
                          ),
                        ),
                      ),
              // Right half logic
              if (widget.oldFill == 1.0)
                Positioned(
                  right: -offset,
                  top: offset * 0.5,
                  child: Transform.rotate(
                    angle: angle,
                    child: Opacity(
                      opacity: opacity,
                      child: ClipRect(
                        clipper: _HalfClipper(isLeft: false),
                        child: const Icon(Icons.favorite, color: Colors.red, size: 28),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HalfClipper extends CustomClipper<Rect> {
  final bool isLeft;
  _HalfClipper({required this.isLeft});

  @override
  Rect getClip(Size size) {
    if (isLeft) {
      return Rect.fromLTWH(0, 0, size.width / 2, size.height);
    } else {
      return Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height);
    }
  }

  @override
  bool shouldReclip(_HalfClipper oldClipper) => isLeft != oldClipper.isLeft;
}
