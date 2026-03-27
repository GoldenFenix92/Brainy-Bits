import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/app_assets.dart';

/// A widget that renders a confetti/celebration animation overlay using SVGs.
class CelebrationOverlay extends StatefulWidget {
  final Widget child;
  final bool celebrating;
  const CelebrationOverlay({
    super.key,
    required this.child,
    required this.celebrating,
  });

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<_ConfettiPiece> _pieces;
  final Random _rng = Random();

  static const List<String> _svgAssets = [
    AppAssets.uiBalloon,
    AppAssets.uiCelebrationParty,
    AppAssets.uiConfettiFan,
    AppAssets.uiSparkles,
    AppAssets.uiGlowStar,
    AppAssets.uiVictoryTrophy,
    AppAssets.uiScoreStar,
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..addListener(() => setState(() {}));
    _pieces = _generatePieces();
  }

  @override
  void didUpdateWidget(covariant CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.celebrating && !oldWidget.celebrating) {
      _pieces = _generatePieces();
      _controller.forward(from: 0);
    }
    if (!widget.celebrating) {
      _controller.reset();
    }
  }

  List<_ConfettiPiece> _generatePieces() {
    return List.generate(20, (_) => _ConfettiPiece(
      assetPath: _svgAssets[_rng.nextInt(_svgAssets.length)],
      x: _rng.nextDouble(),
      delay: _rng.nextDouble() * 0.5,
      speed: 0.4 + _rng.nextDouble() * 0.6,
      size: 30 + _rng.nextDouble() * 20,
      wobble: (_rng.nextDouble() - 0.5) * 0.15,
      rotation: _rng.nextDouble() * 2 * pi,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.celebrating)
          ..._pieces.map((piece) {
            final t = ((_controller.value - piece.delay) * piece.speed).clamp(0.0, 1.0);
            if (t <= 0) return const SizedBox.shrink();

            return Positioned(
              left: MediaQuery.of(context).size.width * (piece.x + piece.wobble * t),
              top: MediaQuery.of(context).size.height * t * 1.2 - piece.size,
              child: Opacity(
                opacity: (1.0 - t).clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: piece.rotation + t * pi,
                  child: SvgPicture.asset(
                    piece.assetPath,
                    width: piece.size,
                    height: piece.size,
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _ConfettiPiece {
  final String assetPath;
  final double x;
  final double delay;
  final double speed;
  final double size;
  final double wobble;
  final double rotation;
  _ConfettiPiece({
    required this.assetPath,
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.wobble,
    required this.rotation,
  });
}
