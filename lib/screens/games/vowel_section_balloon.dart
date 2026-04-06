import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../widgets/failure_flash.dart';
import 'alphabet_game_screen.dart';
import '../../utils/app_assets.dart';

/// Section 3 – Balloon Hunt: physics balloons, pop the correct ones.
class VowelBalloonSection extends StatefulWidget {
  final String letter;
  final VowelData vowel;
  final VoidCallback onComplete;
  final VoidCallback onNext;
  final VoidCallback? onError;
  final bool isCompleted;

  const VowelBalloonSection({
    super.key,
    required this.letter,
    required this.vowel,
    required this.onComplete,
    required this.onNext,
    this.onError,
    required this.isCompleted,
  });

  @override
  State<VowelBalloonSection> createState() => _VowelBalloonSectionState();
}

class _Balloon {
  final String letter;
  final bool isCorrect;
  Offset pos;
  Offset vel;
  final Color color;
  bool popped = false;
  bool celebrate = false;

  _Balloon({
    required this.letter,
    required this.isCorrect,
    required this.pos,
    required this.vel,
    required this.color,
  });
}

const double _kBalloonSize = 68.0;
// wrongLetters generated dynamically during spawn

class _VowelBalloonSectionState extends State<VowelBalloonSection> {
  final Random _rng = Random();
  late List<_Balloon> _balloons;
  Timer? _ticker;
  int _correctLeft = 0;
  int _popped = 0;
  bool _done = false;
  bool _failed = false; // flash on wrong pop
  int _wrongPops = 0;
  Size _playAreaSize = Size.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  void _init() {
    final size = MediaQuery.of(context).size;
    _spawnBalloons(size);
    _ticker = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  void _spawnBalloons(Size size) {
    final correctCount = 3 + _rng.nextInt(3); // 3-5
    const wrongCount = 5;
    _correctLeft = correctCount;
    _balloons = [];

    const alphabet = 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ';
    final wrongPool = List<String>.generate(alphabet.length, (i) => alphabet[i])
      ..remove(widget.letter)
      ..shuffle(_rng);

    for (int i = 0; i < correctCount; i++) {
      _balloons.add(_Balloon(
        letter: widget.letter,
        isCorrect: true,
        pos: Offset(
          _kBalloonSize + _rng.nextDouble() * (size.width - _kBalloonSize * 2),
          _kBalloonSize + _rng.nextDouble() * (size.height * 0.5),
        ),
        vel: Offset(
          (1.5 + _rng.nextDouble() * 1.5) * (_rng.nextBool() ? 1 : -1),
          (-1.5 - _rng.nextDouble() * 1.5),
        ),
        color: widget.vowel.color,
      ));
    }
    for (int i = 0; i < wrongCount; i++) {
      _balloons.add(_Balloon(
        letter: wrongPool[i % wrongPool.length],
        isCorrect: false,
        pos: Offset(
          _kBalloonSize + _rng.nextDouble() * (size.width - _kBalloonSize * 2),
          _kBalloonSize + _rng.nextDouble() * (size.height * 0.5),
        ),
        vel: Offset(
          (1.2 + _rng.nextDouble()) * (_rng.nextBool() ? 1 : -1),
          (-1.2 - _rng.nextDouble()),
        ),
        color: Colors.grey.shade400,
      ));
    }
  }

  void _tick() {
    if (!mounted || _done || _playAreaSize == Size.zero) return;
    setState(() {
      for (final b in _balloons) {
        if (b.popped) continue;
        b.pos = b.pos + b.vel;
        // Bounce off left/right
        if (b.pos.dx < _kBalloonSize / 2) {
          b.pos = Offset(_kBalloonSize / 2, b.pos.dy);
          b.vel = Offset(b.vel.dx.abs(), b.vel.dy);
        } else if (b.pos.dx > _playAreaSize.width - _kBalloonSize / 2) {
          b.pos = Offset(_playAreaSize.width - _kBalloonSize / 2, b.pos.dy);
          b.vel = Offset(-b.vel.dx.abs(), b.vel.dy);
        }

        // Bounce off top/bottom
        if (b.pos.dy < _kBalloonSize / 2) {
          b.pos = Offset(b.pos.dx, _kBalloonSize / 2);
          b.vel = Offset(b.vel.dx, b.vel.dy.abs());
        } else if (b.pos.dy > _playAreaSize.height - _kBalloonSize / 2) {
          b.pos = Offset(b.pos.dx, _playAreaSize.height - _kBalloonSize / 2);
          b.vel = Offset(b.vel.dx, -b.vel.dy.abs());
        }

        // Balloon–balloon collisions
        for (final other in _balloons) {
          if (b == other || other.popped) continue;
          final diff = b.pos - other.pos;
          final dist = diff.distance;
          if (dist < _kBalloonSize && dist > 0) {
            final norm = diff / dist;
            b.vel = norm * b.vel.distance;
            other.vel = -norm * other.vel.distance;
          }
        }
      }
    });
  }

  void _onBalloonTap(_Balloon b) {
    if (b.popped || _done) return;
    setState(() {
      b.popped = true;
      if (b.isCorrect) {
        _popped++;
        _correctLeft--;
        b.celebrate = true;
        if (_correctLeft == 0) {
          _done = true;
          _ticker?.cancel();
          if (!widget.isCompleted) widget.onComplete();
        }
      } else {
        _wrongPops++;
        _failed = true;
        if (widget.onError != null) widget.onError!();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) setState(() => _failed = false);
        });
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return Column(
        children: [
          // header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                Text(
                  '¡Atrapa los globos con la "${widget.letter}"!',
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Toca solo los globos con la letra correcta',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),

          // counters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Chip(
                    label: '⬆ Correctos: $_popped',
                    color: Colors.green.shade400),
                const SizedBox(width: 12),
                _Chip(
                    label: '✗ Errores: $_wrongPops',
                    color: Colors.red.shade400),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // balloon stage
          Expanded(
            child: LayoutBuilder(builder: (ctx, constraints) {
              // Keep tracking the current size so physics engine knows bounds
              if (_playAreaSize.width != constraints.maxWidth ||
                  _playAreaSize.height != constraints.maxHeight) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      _playAreaSize =
                          Size(constraints.maxWidth, constraints.maxHeight);
                    });
                  }
                });
              }

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                color: _failed
                    ? Colors.red.withAlpha(30)
                    : widget.vowel.colorLight,
                child: _done
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              AppAssets.uiConfettiFan,
                              width: 80,
                              height: 80,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '¡Atrapaste todos los globos!',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: widget.vowel.color,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Stack(
                        children: [
                          ..._balloons
                              .where((b) => !b.popped)
                              .map((b) => Positioned(
                                    left: b.pos.dx - _kBalloonSize / 2,
                                    top: b.pos.dy - _kBalloonSize / 2,
                                    child: GestureDetector(
                                      onTap: () => _onBalloonTap(b),
                                      child: _BalloonWidget(
                                        letter: b.letter,
                                        color: b.color,
                                        size: _kBalloonSize,
                                      ),
                                    ),
                                  )),
                          if (_failed)
                            FailureFlash(key: ValueKey('balloon_fail_$_wrongPops')),
                        ],
                      ),
              );
            }),
          ),

          // next button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), // Increased bottom padding
            child: AnimatedOpacity(
              opacity: _done ? 1.0 : 0.35,
              duration: const Duration(milliseconds: 400),
              child: ElevatedButton.icon(
                onPressed: _done ? widget.onNext : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.vowel.color,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text(
                  '¡Siguiente: Arrastra la letra!',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          Visibility(
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            visible: !_done,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                'Captura todos los globos correctos',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _BalloonWidget extends StatelessWidget {
  final String letter;
  final Color color;
  final double size;

  const _BalloonWidget(
      {required this.letter, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Balloon body
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  color.withAlpha(200),
                  color,
                ],
                center: const Alignment(-0.3, -0.4),
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withAlpha(100),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Center(
              child: Text(
                letter,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // Balloon string
          Positioned(
            bottom: 0,
            child: Container(
              width: 1.5,
              height: size * 0.2,
              color: color.withAlpha(160),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label,
        style:
            TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13),
      ),
    );
  }
}
