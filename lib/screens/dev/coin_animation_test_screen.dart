import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../utils/app_assets.dart';

class CoinAnimationTestScreen extends StatefulWidget {
  const CoinAnimationTestScreen({super.key});

  @override
  State<CoinAnimationTestScreen> createState() => _CoinAnimationTestScreenState();
}

class _CoinAnimationTestScreenState extends State<CoinAnimationTestScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isInfinite = true;
  double _animationSpeed = 1000; // in milliseconds

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _animationSpeed.toInt()),
    );

    if (_isInfinite) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateAnimationMode(bool infinite) {
    setState(() {
      _isInfinite = infinite;
      if (_isInfinite) {
        _controller.repeat();
      } else {
        _controller.stop();
        _controller.value = 0.0;
      }
    });
  }

  void _updateSpeed(double speed) {
    setState(() {
      _animationSpeed = speed;
      _controller.duration = Duration(milliseconds: speed.toInt());
      if (_isInfinite && _controller.isAnimating) {
        _controller.repeat();
      }
    });
  }

  void _playOnce() {
    if (!_isInfinite) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Animación de Monedas'),
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.blueGrey.shade900,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Controles
              Card(
                color: Colors.blueGrey.shade800,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Controles de Animación',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Modo de Giro:',
                            style: TextStyle(color: Colors.white70),
                          ),
                          ToggleButtons(
                            isSelected: [_isInfinite, !_isInfinite],
                            onPressed: (index) {
                              _updateAnimationMode(index == 0);
                            },
                            color: Colors.white54,
                            selectedColor: Colors.amber,
                            fillColor: Colors.amber.withValues(alpha: 0.2),
                            borderColor: Colors.blueGrey,
                            selectedBorderColor: Colors.amber,
                            borderRadius: BorderRadius.circular(8),
                            children: const [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Infinito (Loop)'),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Giro Único'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Text(
                            'Velocidad:',
                            style: TextStyle(color: Colors.white70),
                          ),
                          Expanded(
                            child: Slider(
                              value: _animationSpeed,
                              min: 200,
                              max: 4000,
                              divisions: 38,
                              activeColor: Colors.amber,
                              inactiveColor: Colors.blueGrey,
                              label: '${_animationSpeed.toInt()} ms',
                              onChanged: _updateSpeed,
                            ),
                          ),
                          Text(
                            '${_animationSpeed.toInt()} ms',
                            style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (!_isInfinite)
                        Center(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.blueGrey.shade900,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 12),
                            ),
                            onPressed: _playOnce,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('GIRAR AHORA'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Monedas
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CoinWidget(
                    name: 'Bronce',
                    frontAsset: AppAssets.uiCoinBronzeFront,
                    backAsset: AppAssets.uiCoinBronzeBack,
                    animation: _controller,
                  ),
                  _CoinWidget(
                    name: 'Plata',
                    frontAsset: AppAssets.uiCoinSilverFront,
                    backAsset: AppAssets.uiCoinSilverBack,
                    animation: _controller,
                  ),
                  _CoinWidget(
                    name: 'Oro',
                    frontAsset: AppAssets.uiCoinGoldFront,
                    backAsset: AppAssets.uiCoinGoldBack,
                    animation: _controller,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoinWidget extends StatelessWidget {
  final String name;
  final String frontAsset;
  final String backAsset;
  final Animation<double> animation;

  const _CoinWidget({
    required this.name,
    required this.frontAsset,
    required this.backAsset,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final angle = animation.value * math.pi * 2;
            final isFront = (angle % (math.pi * 2)) < math.pi / 2 ||
                (angle % (math.pi * 2)) >= math.pi * 1.5;

            Widget side = isFront
                ? Image.asset(frontAsset, width: 100, height: 100)
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: Image.asset(backAsset, width: 100, height: 100),
                  );

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateY(angle),
              child: side,
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
