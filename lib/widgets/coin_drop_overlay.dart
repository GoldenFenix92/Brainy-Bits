import 'package:flutter/material.dart';
import '../utils/app_assets.dart';
import '../providers/app_state_provider.dart';

class CoinDropOverlay {
  static void show(BuildContext context, dynamic ref, {required int amount, required String coinType}) {
    // coinType can be 'bronze', 'silver', 'gold'
    String imagePath;
    if (coinType == 'bronze') {
      imagePath = AppAssets.uiCoinBronzeFront;
    } else if (coinType == 'silver') {
      imagePath = AppAssets.uiCoinSilverFront;
    } else {
      imagePath = AppAssets.uiCoinGoldFront;
    }

    OverlayState? overlayState = Overlay.of(context);
    late OverlayEntry overlayEntry;
    // Reproducir sonido de moneda volando/cayendo de inmediato
    ref.read(sfxProvider.notifier).playIndependentSfx('audio/moneda.wav');

    overlayEntry = OverlayEntry(
      builder: (context) {
        return _CoinDropAnimation(
          imagePath: imagePath,
          amount: amount,
          onComplete: () {
            // Actualizar monedas al final de la animación visual
            final activeProfile = ref.read(activeProfileProvider);
            if (activeProfile != null) {
              ref.read(profilesProvider.notifier).addCoins(activeProfile.id, amount);
            }
            overlayEntry.remove();
          },
        );
      },
    );

    overlayState.insert(overlayEntry);
  }
}

class _CoinDropAnimation extends StatefulWidget {
  final String imagePath;
  final int amount;
  final VoidCallback onComplete;

  const _CoinDropAnimation({
    required this.imagePath,
    required this.amount,
    required this.onComplete,
  });

  @override
  _CoinDropAnimationState createState() => _CoinDropAnimationState();
}

class _CoinDropAnimationState extends State<_CoinDropAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _yDropAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    
    // Drop from top to middle
    _yDropAnimation = Tween<double>(begin: -100, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4, curve: Curves.bounceOut)),
    );

    // Scale up slightly then down
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.5, end: 1.5).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween<double>(begin: 1.5, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 30),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_controller);

    // Fade out at the end
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.7, 1.0)),
    );

    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Center(
              child: Transform.translate(
                offset: Offset(0, _yDropAnimation.value),
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Opacity(
                    opacity: _opacityAnimation.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(widget.imagePath, width: 80, height: 80),
                        const SizedBox(height: 10),
                        Text(
                          '+${widget.amount}',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
