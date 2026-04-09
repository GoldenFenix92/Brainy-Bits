import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/celebration_overlay.dart';
import '../../widgets/animated_multiplier_badge.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../../widgets/game_top_bar.dart';
import '../../utils/sound_manager.dart';
import '../../utils/app_assets.dart';
import '../../widgets/game_instructions_dialog.dart';
import '../../widgets/power_up_bar.dart';

// ── Color data ──────────────────────────────────────────────────────────────

class _ColorData {
  final String name;
  final Color color;
  final String assetPath;
  const _ColorData(this.name, this.color, this.assetPath);
}

const List<_ColorData> _primaryColors = [
  _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple),
  _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
  _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar),
];

const List<_ColorData> _secondaryColors = [
  _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen),
  _ColorData('Naranja', Color(0xFFFB8C00), AppAssets.foodOrange),
  _ColorData('Morado', Color(0xFF8E24AA), AppAssets.foodGrapesPurple),
];

// Combine all for general use
const List<_ColorData> _allColors = [
  ..._primaryColors,
  ..._secondaryColors,
  _ColorData('Rosa', Color(0xFFE91E63), AppAssets.natureFlowerPink),
  _ColorData('Café', Color(0xFF795548), AppAssets.foodChocolate),
  _ColorData('Celeste', Color(0xFF29B6F6), AppAssets.natureCloud),
  _ColorData('Gris', Color(0xFF9E9E9E), AppAssets.animalElephant),
];

class _MixChallenge {
  final _ColorData c1, c2, result;
  const _MixChallenge(this.c1, this.c2, this.result);
}

const List<_MixChallenge> _mixChallenges = [
  _MixChallenge(
    _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple),
    _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar),
    _ColorData('Naranja', Color(0xFFFB8C00), AppAssets.foodOrange),
  ),
  _MixChallenge(
    _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
    _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar),
    _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen),
  ),
  _MixChallenge(
    _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple),
    _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
    _ColorData('Morado', Color(0xFF8E24AA), AppAssets.foodGrapesPurple),
  ),
];

class _ColorTarget {
  final String assetPath;
  final _ColorData correctColor;
  const _ColorTarget(this.assetPath, this.correctColor);
}

const List<_ColorTarget> _targets = [
  _ColorTarget(AppAssets.foodApple,
      _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple)),
  _ColorTarget(AppAssets.natureLeafGreen,
      _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen)),
  _ColorTarget(AppAssets.natureSun,
      _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar)),
  _ColorTarget(AppAssets.foodOrange,
      _ColorData('Naranja', Color(0xFFFB8C00), AppAssets.foodOrange)),
  _ColorTarget(AppAssets.foodGrapesPurple,
      _ColorData('Morado', Color(0xFF8E24AA), AppAssets.foodGrapesPurple)),
  _ColorTarget(AppAssets.natureFlowerPink,
      _ColorData('Rosa', Color(0xFFE91E63), AppAssets.natureFlowerPink)),
  _ColorTarget(AppAssets.foodChocolate,
      _ColorData('Café', Color(0xFF795548), AppAssets.foodChocolate)),
  _ColorTarget(AppAssets.natureCloud,
      _ColorData('Celeste', Color(0xFF29B6F6), AppAssets.natureCloud)),
  _ColorTarget(AppAssets.animalElephant,
      _ColorData('Gris', Color(0xFF9E9E9E), AppAssets.animalElephant)),
  _ColorTarget(AppAssets.objShapeCircleBlue,
      _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue)),
];

class ColorGameScreen extends ConsumerStatefulWidget {
  final int level;
  const ColorGameScreen({super.key, required this.level});

  @override
  ConsumerState<ColorGameScreen> createState() => _ColorGameScreenState();
}

class _ColorGameScreenState extends ConsumerState<ColorGameScreen>
    with TickerProviderStateMixin {
  final Random _rng = Random();
  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  int _consecutiveErrors = 0;
  int _questionsAnswered = 0;
  static const int _totalQuestions = 8;
  bool _celebrating = false;
  bool _isInteracting = false;
  bool _isPaused = false;
  Timer? _timer;
  int _timeLeft = 0;
  UniqueKey? _bonusTriggerKey;
  int _bonusSeconds = 0;

  bool get _hasTimer => widget.level >= 6;
  int get _timerLimit {
    if (widget.level <= 7) return 12;
    if (widget.level <= 9) return 10;
    return 8;
  }

  bool get _isDragMode => widget.level <= 3;
  bool get _isMixMode => widget.level >= 4 && widget.level <= 6;
  bool get _isReverseMixMode => widget.level >= 7;

  // Mode state - Drag
  late _ColorTarget _currentTarget;
  late List<_ColorData> _colorOptions;
  _ColorData? _droppedColor;
  bool _dragAnswered = false;

  // Mode state - Mix
  late _MixChallenge _currentMix;
  _ColorData? _mixResult;
  bool _mixAnswered = false;
  List<_ColorData> _mixOptions = [];

  // Mode state - Reverse Mix (Exam)
  late _MixChallenge _reverseMixTarget;
  late List<_MixChallenge> _reverseMixOptions;
  _MixChallenge? _reverseMixSelected;
  bool _reverseMixAnswered = false;
  
  _ColorData? _wandTipColor;
  _MixChallenge? _wandTipChallenge;

  late AnimationController _handCtrl;
  late Animation<Offset> _handAnim;
  late Animation<double> _handOpacity;
  late AnimationController _multiplierController;

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _generateQuestion();
    _handCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800));
    _handAnim = Tween<Offset>(
            begin: const Offset(0, -300), end: const Offset(0, 40))
        .animate(CurvedAnimation(parent: _handCtrl, curve: Curves.easeInOut));
    _handOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20),
    ]).animate(_handCtrl);
    if (_isDragMode && widget.level == 1) _handCtrl.repeat();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['colors'] ?? false;
          if (!hasShown) {
             _showInstructions(isFirstTime: true);
          }
        } else {
           _showInstructions();
        }
      });
    }
  }

  void _showInstructions({bool isFirstTime = false}) {
    if (_celebrating) return;
    
    setState(() => _isPaused = true);
    GameInstructionsDialog.show(
      context: context,
      steps: [
        const InstructionStep(
          title: 'Aprende los Colores',
          description: 'Observa el objeto dibujado y arrastra la cubeta del color correcto para pintarlo.',
          visual: Icon(Icons.palette, size: 80, color: Colors.blueAccent),
        ),
        const InstructionStep(
          title: '¡A Mezclar!',
          description: 'En niveles avanzados, tendrás que mezclar colores para conseguir uno nuevo. ¡Inténtalo!',
          visual: Icon(Icons.color_lens, size: 80, color: Colors.orangeAccent),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'colors');
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _handCtrl.dispose();
    _multiplierController.dispose();
    super.dispose();
  }

  void _generateQuestion({bool isNext = false}) {
    if (_isDragMode) {
      final pool = _targets
          .where(
              (t) => _primaryColors.any((c) => c.name == t.correctColor.name))
          .toList();
      _currentTarget = pool[_rng.nextInt(pool.length)];
      final wrongOptions = _primaryColors
          .where((c) => c.name != _currentTarget.correctColor.name)
          .toList()
        ..shuffle(_rng);
      _colorOptions = [_currentTarget.correctColor, ...wrongOptions]
        ..shuffle(_rng);
      _droppedColor = null;
      _dragAnswered = false;
    } else if (_isMixMode) {
      _currentMix = _mixChallenges[_rng.nextInt(_mixChallenges.length)];
      final wrong = _allColors
          .where((c) => c.name != _currentMix.result.name)
          .toList()
        ..shuffle(_rng);
      _mixOptions = [_currentMix.result, ...wrong.take(3)]..shuffle(_rng);
      _mixResult = null;
      _mixAnswered = false;
    } else if (_isReverseMixMode) {
      _reverseMixTarget = _mixChallenges[_rng.nextInt(_mixChallenges.length)];
      final wrong = _mixChallenges
          .where((m) => m.result.name != _reverseMixTarget.result.name)
          .toList()
        ..shuffle(_rng);
      _reverseMixOptions = [_reverseMixTarget, ...wrong.take(2)]..shuffle(_rng);
      _reverseMixSelected = null;
      _reverseMixAnswered = false;
    }
    _wandTipColor = null;
    _wandTipChallenge = null;
    if (isNext) _consecutiveErrors = 0;
    if (_hasTimer) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = _timerLimit;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_isPaused) return;

      setState(() {
        if (_timeLeft > 0) _timeLeft--;
      });
      if (_timeLeft <= 0) {
        t.cancel();
        _onTimeUp();
      }
    });
  }

  void _onTimeUp() {
    if (_dragAnswered || _mixAnswered || _reverseMixAnswered) return;
    _consecutiveErrors++;
    _triggerError();
    
    // Restart timer for the same question
    if (_lives > 0) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) _startTimer();
      });
    }
  }

  void _handleCorrect() {
    SoundManager.playSuccess();
    ref.read(gameStreakProvider.notifier).addHit(context);
    _sessionScore += 10 * _multiplier;
    if (_multiplier < 5) _multiplier++;
    if (_hasTimer) {
      setState(() {
        _timeLeft += 3;
        _bonusSeconds = 3;
        _bonusTriggerKey = UniqueKey();
      });
    }
  }

  void _triggerError() {
    // Escudo Protector
    final activePower = ref.read(activePowerUpProvider);
    if (activePower == 'shield') {
      ref.read(profilesProvider.notifier).useItem(ref.read(activeProfileProvider)!.id, 'shield');
      ref.read(activePowerUpProvider.notifier).state = null;
      ref.read(sfxProvider.notifier).playIndependentSfx('audio/shield_impact.wav');
      
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('¡Escudo activado! El error fue bloqueado.'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));
      ref.read(gameStreakProvider.notifier).resetStreak();
      return;
    }

    SoundManager.playError();
    setState(() {
      _multiplier = 1;
      _errorCount++;
      if (_lives > 0) _lives--;
      ref.read(gameStreakProvider.notifier).resetStreak();
    });
    if (_lives == 0) {
      _timer?.cancel();
      _handleGameOver();
    }
  }

  void _handleWrong() {
    _timer?.cancel();
    _consecutiveErrors++;
    _triggerError();
  }

  void _addPointsToProfile() {
    final isMultiplayer = ref.read(isMultiplayerModeProvider);
    final profiles = ref.read(profilesProvider);
    if (!isMultiplayer) {
      final currentProfile = ref.read(activeProfileProvider);
      if (currentProfile != null) {
        ref
            .read(profilesProvider.notifier)
            .updateScore(currentProfile.id, _sessionScore);
      }
    } else {
      final currentTurn = ref.read(currentPlayerTurnProvider);
      if (currentTurn == 0) {
        ref.read(player1ScoreProvider.notifier).state = _sessionScore;
        ref
            .read(profilesProvider.notifier)
            .updateScore(profiles[0].id, _sessionScore);
      } else {
        ref.read(player2ScoreProvider.notifier).state = _sessionScore;
        ref
            .read(profilesProvider.notifier)
            .updateScore(profiles[1].id, _sessionScore);
      }
    }
  }

  void _handleGameOver() {
    _addPointsToProfile();
    GameNotification.showGameOver(
      context: context,
      level: widget.level,
      score: _sessionScore,
      onRestartLevel: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => ColorGameScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => const ColorGameScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _next() {
    if (!mounted) return;
    setState(() {
      _questionsAnswered++;
      if (_questionsAnswered >= _totalQuestions) {
        _onLevelComplete();
      } else {
        _generateQuestion(isNext: true);
      }
    });
  }

  Widget _buildDragMode() {
    final isCorrect = _droppedColor?.color == _currentTarget.correctColor.color;
    return Listener(
      onPointerDown: (_) {
        if (!_isInteracting) setState(() => _isInteracting = true);
      },
      onPointerUp: (_) {
        if (_isInteracting) setState(() => _isInteracting = false);
      },
      onPointerCancel: (_) {
        if (_isInteracting) setState(() => _isInteracting = false);
      },
      child: Column(
        children: [
          const SizedBox(height: 10),
          const Text('¡Arrastra el color correcto!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              DragTarget<_ColorData>(
                onAcceptWithDetails: (details) {
                  if (_dragAnswered || _isPaused) return;
                  final dropped = details.data;
                  final correct =
                      dropped.name == _currentTarget.correctColor.name;
                  setState(() {
                    _droppedColor = dropped;
                    _dragAnswered = true;
                  });
                  if (correct) {
                    _handleCorrect();
                    Future.delayed(const Duration(milliseconds: 1200), _next);
                  } else {
                    _handleWrong();
                    // Allow retry after show error
                    Future.delayed(const Duration(milliseconds: 1500), () {
                      if (mounted) {
                        setState(() {
                          _droppedColor = null;
                          _dragAnswered = false;
                          if (_hasTimer) _startTimer();
                        });
                      }
                    });
                  }
                },
                builder: (context, candidates, rejected) {
                  final hovering = candidates.isNotEmpty;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: _droppedColor?.color ??
                          (_dragAnswered
                              ? Colors.grey.shade200
                              : Colors.grey.shade100),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: hovering
                              ? Colors.white
                              : (_dragAnswered
                                  ? (isCorrect ? Colors.green : Colors.red)
                                  : Colors.grey.shade400),
                          width: hovering ? 4 : 2.5),
                      boxShadow: [
                        BoxShadow(
                            color: (_droppedColor?.color ?? Colors.grey)
                                .withAlpha(hovering ? 200 : 100),
                            blurRadius: hovering ? 24 : 12)
                      ],
                    ),
                    child: Center(
                      child: SvgPicture.asset(_currentTarget.assetPath,
                          width: 100, height: 100),
                    ),
                  );
                },
              ),
              if (!_dragAnswered && widget.level == 1 && !_isInteracting)
                AnimatedBuilder(
                  animation: _handCtrl,
                  builder: (context, child) {
                    return Positioned(
                      bottom: _handAnim.value.dy,
                      child: Opacity(
                        opacity: _handOpacity.value,
                        child: const Icon(Icons.pan_tool_alt,
                            size: 70, color: Colors.indigoAccent),
                      ),
                    );
                  },
                ),
            ],
          ),
          if (_dragAnswered)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                  isCorrect
                      ? '¡Correcto! ✅'
                      : '¡Era ${_currentTarget.correctColor.name}! ❌',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isCorrect ? Colors.green : Colors.red)),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: _colorOptions.map((c) {
                return Draggable<_ColorData>(
                  data: c,
                  feedback: _ColorBucket(data: c, size: 70, opacity: 0.85),
                  childWhenDragging:
                      _ColorBucket(data: c, size: 64, opacity: 0.3),
                  child: Container(
                    decoration: BoxDecoration(
                      border: _wandTipColor == c 
                        ? Border.all(color: Colors.yellowAccent, width: 4)
                        : null,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _ColorBucket(data: c, size: 64),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMixMode() {
    return Column(
      children: [
        const SizedBox(height: 10),
        const Spacer(),
        const Text('¿Qué color obtienes al mezclar?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ColorCircle(
                color: _currentMix.c1.color,
                assetPath: _currentMix.c1.assetPath,
                label: _currentMix.c1.name,
                size: 80),
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('+',
                    style:
                        TextStyle(fontSize: 36, fontWeight: FontWeight.bold))),
            _ColorCircle(
                color: _currentMix.c2.color,
                assetPath: _currentMix.c2.assetPath,
                label: _currentMix.c2.name,
                size: 80),
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('=',
                    style:
                        TextStyle(fontSize: 36, fontWeight: FontWeight.bold))),
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _mixResult?.color ?? Colors.grey.shade200,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade400, width: 2),
                boxShadow: _mixResult != null
                    ? [
                        BoxShadow(
                            color: _mixResult!.color.withAlpha(140),
                            blurRadius: 16)
                      ]
                    : null,
              ),
              child: Center(
                child: _mixResult != null
                    ? SvgPicture.asset(_mixResult!.assetPath,
                        width: 40, height: 40)
                    : Text('?',
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade400)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: _mixOptions.map((c) {
            Color border = !_mixAnswered
                ? Colors.transparent
                : (c.name == _currentMix.result.name
                    ? Colors.white
                    : (c == _mixResult ? Colors.red : Colors.transparent));
            return GestureDetector(
              onTap: () {
                if (_mixAnswered || _isPaused) return;
                final correct = c.name == _currentMix.result.name;
                setState(() {
                  _mixAnswered = true;
                  _mixResult = c;
                });
                if (correct) {
                  _handleCorrect();
                  Future.delayed(const Duration(milliseconds: 1100), _next);
                } else {
                  _handleWrong();
                  // For mix mode, we stay on it
                  Future.delayed(const Duration(milliseconds: 1500), () {
                    if (mounted) {
                      setState(() {
                        _mixResult = null;
                        _mixAnswered = false;
                        if (_hasTimer) _startTimer();
                      });
                    }
                  });
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: c.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _wandTipColor == c ? Colors.yellowAccent : border, 
                    width: _wandTipColor == c ? 5.0 : 3.5
                  ),
                  boxShadow: [
                    BoxShadow(color: c.color.withAlpha(130), blurRadius: 8)
                  ],
                ),
                child: Center(
                    child: Text(c.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white))),
              ),
            );
          }).toList(),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildReverseMixMode() {
    return Column(
      children: [
        const SizedBox(height: 10),
        const Text(
          '¿Qué mezcla forma este color?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        _ColorCircle(
          color: _reverseMixTarget.result.color,
          assetPath: _reverseMixTarget.result.assetPath,
          label: _reverseMixTarget.result.name,
          size: 100,
        ),
        const SizedBox(height: 40),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _reverseMixOptions.length,
            itemBuilder: (context, index) {
              final challenge = _reverseMixOptions[index];
              final isSelected = _reverseMixSelected == challenge;
              final isCorrect = challenge == _reverseMixTarget;

              Color borderColor = Colors.black12;
              if (_reverseMixAnswered) {
                if (isCorrect) {
                  borderColor = Colors.green;
                } else if (isSelected) {
                  borderColor = Colors.red;
                }
              } else if (isSelected) {
                borderColor = Colors.indigo;
              }

              return GestureDetector(
                onTap: _reverseMixAnswered
                    ? null
                    : () {
                        setState(() {
                          _reverseMixSelected = challenge;
                          _reverseMixAnswered = true;
                        });
                        if (isCorrect) {
                          _handleCorrect();
                          Future.delayed(
                              const Duration(milliseconds: 1200), _next);
                        } else {
                          _handleWrong();
                          Future.delayed(const Duration(milliseconds: 1500), () {
                            if (mounted) {
                              setState(() {
                                _reverseMixSelected = null;
                                _reverseMixAnswered = false;
                                if (_hasTimer) _startTimer();
                              });
                            }
                          });
                        }
                      },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: _wandTipChallenge == challenge ? Colors.yellowAccent : borderColor, 
                        width: _wandTipChallenge == challenge ? 5 : 3
                      ),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withAlpha(10), blurRadius: 4)
                      ],
                    ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ColorBucket(data: challenge.c1, size: 40),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text('+',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                      ),
                      _ColorBucket(data: challenge.c2, size: 40),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _onLevelComplete() {
    _timer?.cancel();
    _addPointsToProfile();
    setState(() => _celebrating = true);

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'colors', widget.level + 1);
    }

    final isMultiplayer = ref.read(isMultiplayerModeProvider);
    final currentTurn = ref.read(currentPlayerTurnProvider);
    final profiles = ref.read(profilesProvider);
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      setState(() => _celebrating = false);
      if (!isMultiplayer) {
        GameNotification.showLevelComplete(
            context: context,
            level: widget.level,
            score: _sessionScore,
            hasNextLevel: widget.level < 10,
            onMenu: () => Navigator.pop(context),
            onNextLevel: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => ColorGameScreen(level: widget.level + 1))));
      } else {
        if (currentTurn == 0) {
          GameNotification.showTurnChange(
              context: context,
              p1Name: profiles[0].name,
              sessionScore: _sessionScore,
              p2Name: profiles[1].name,
              p2AvatarPath: profiles[1].localAvatarPath,
              p2AvatarUrl: profiles[1].avatarUrl,
              onNextTurn: () {
                ref.read(currentPlayerTurnProvider.notifier).state = 1;
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ColorGameScreen(level: widget.level)));
              });
        } else {
          int p1Score = ref.read(player1ScoreProvider);
          GameNotification.showWinner(
              context: context,
              p1Name: profiles[0].name,
              p1Score: p1Score,
              p2Name: profiles[1].name,
              p2Score: _sessionScore,
              level: widget.level,
              hasNextLevel: widget.level < 10,
              onMenu: () => Navigator.pop(context),
              onNextLevel: () {
                ref.read(currentPlayerTurnProvider.notifier).state = 0;
                ref.read(player1ScoreProvider.notifier).state = 0;
                ref.read(player2ScoreProvider.notifier).state = 0;
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            ColorGameScreen(level: widget.level + 1)));
              });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMultiplayer = ref.watch(isMultiplayerModeProvider);
    final currentTurn = ref.watch(currentPlayerTurnProvider);
    final profiles = ref.watch(profilesProvider);
    final currentProfile = isMultiplayer
        ? (profiles.isNotEmpty ? profiles[currentTurn] : null)
        : ref.watch(activeProfileProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await GameNotification.showExitConfirmation(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: CelebrationOverlay(
        celebrating: _celebrating,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(isMultiplayer
                ? 'Colores – ${currentProfile?.name ?? ''}'
                : 'Colores – Nivel ${widget.level}'),
            backgroundColor:
                isMultiplayer ? Colors.deepPurpleAccent : Colors.pink,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final shouldPop =
                    await GameNotification.showExitConfirmation(context);
                if (shouldPop && context.mounted) Navigator.of(context).pop();
              },
            ),
            actions: [
              AnimatedMultiplierBadge(
                  multiplier: _multiplier, controller: _multiplierController),
              if (_consecutiveErrors >= 2)
                IconButton(
                  icon: SvgPicture.asset(AppAssets.objLightbulb, width: 28, height: 28),
                  onPressed: () => GameNotification.showTip(context: context, tip: _getTip()),
                ),
              IconButton(
                icon: const Icon(Icons.help_outline, size: 28),
                onPressed: _showInstructions,
              ),
              IconButton(
                  icon: const Icon(Icons.pause, size: 28),
                  onPressed: () {
                    if (!_celebrating && _lives > 0) {
                      setState(() => _isPaused = true);
                    }
                  }),
              const SizedBox(width: 8),
            ],
          ),
          body: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    GameTopBar(
                      timeLeft: _timeLeft,
                      bonusSeconds: _bonusSeconds,
                      bonusTriggerKey: _bonusTriggerKey,
                      lives: _lives,
                      score: _sessionScore,
                      currentLevel: widget.level,
                      hasTimer: _hasTimer,
                    ),
                    Expanded(
                      child: _isDragMode
                          ? _buildDragMode()
                          : (_isMixMode
                              ? _buildMixMode()
                              : _buildReverseMixMode()),
                    ),
                  ],
                ),
              ),
              PauseOverlay(
                isPaused: _isPaused,
                onResume: () => setState(() => _isPaused = false),
                onMenu: () => Navigator.pop(context),
              ),
              if (_errorCount > 0)
                FailureFlash(key: ValueKey('colors_fail_$_errorCount')),
              
              // Poderes
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Consumer(builder: (context, ref, child) {
                    ref.listen(activePowerUpProvider, (prev, next) {
                      if (next == 'wand') {
                        _useWand();
                      }
                    });
                    return const PowerUpBar();
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _useWand() {
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;

    ref.read(profilesProvider.notifier).useItem(profile.id, 'wand');
    ref.read(activePowerUpProvider.notifier).state = null;
    ref.read(sfxProvider.notifier).playIndependentSfx('audio/magic_wand.wav');

    setState(() {
      if (_isDragMode) {
        _wandTipColor = _currentTarget.correctColor;
      } else if (_isMixMode) {
        _wandTipColor = _currentMix.result;
      } else if (_isReverseMixMode) {
        _wandTipChallenge = _reverseMixTarget;
      }
    });

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _wandTipColor = null;
          _wandTipChallenge = null;
        });
      }
    });
  }
  String _getTip() {
    if (_isDragMode) {
      return '¡Fíjate bien! Estamos buscando el color ${_currentTarget.correctColor.name} para pintar este objeto.';
    } else if (_isMixMode) {
      return 'Para obtener el color ${_currentMix.result.name}, debes mezclar ${_currentMix.c1.name} y ${_currentMix.c2.name}.';
    } else {
      return 'Mala memoria... Para formar el ${_reverseMixTarget.result.name} necesitamos combinar ${_reverseMixTarget.c1.name} y ${_reverseMixTarget.c2.name}.';
    }
  }
}

class _ColorBucket extends StatelessWidget {
  final _ColorData data;
  final double size;
  final double opacity;
  const _ColorBucket({required this.data, this.size = 64, this.opacity = 1.0});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: opacity),
          shape: BoxShape.circle,
          border: Border.all(color: data.color.withValues(alpha: opacity), width: 3),
          boxShadow: [
            BoxShadow(
                color: data.color.withAlpha(100),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ]),
      child: Center(
        child: SvgPicture.asset(
          AppAssets.objPaintMono,
          width: size * 0.6,
          height: size * 0.6,
          colorFilter: ColorFilter.mode(data.color.withValues(alpha: opacity), BlendMode.srcIn),
        ),
      ),
    );
  }
}

class _ColorCircle extends StatelessWidget {
  final Color color;
  final String assetPath;
  final String label;
  final double size;
  const _ColorCircle(
      {required this.color,
      required this.assetPath,
      required this.label,
      required this.size});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withAlpha(140), blurRadius: 12)
              ]),
          child: Center(
              child: SvgPicture.asset(assetPath,
                  width: size * 0.5, height: size * 0.5)),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
