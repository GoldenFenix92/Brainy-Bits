import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_state_provider.dart';
import '../../utils/app_assets.dart';
import '../../widgets/celebration_overlay.dart';

import '../../widgets/animated_multiplier_badge.dart';
import '../../widgets/game_top_bar.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/game_instructions_dialog.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../../utils/sound_manager.dart';
import '../../widgets/power_up_bar.dart';

class MathGameScreen extends ConsumerStatefulWidget {
  final int level;
  const MathGameScreen({super.key, required this.level});

  @override
  ConsumerState<MathGameScreen> createState() => _MathGameScreenState();
}

class _MathGameScreenState extends ConsumerState<MathGameScreen> with TickerProviderStateMixin {
  final Random _rng = Random();

  int _a = 0, _b = 0;
  String _operator = '+';
  int _correctAnswer = 0;
  List<int> _options = [];
  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  int _questionsAnswered = 0;
  static const int _totalQuestions = 10;
  bool _answered = false;
  int _consecutiveErrors = 0;
  int? _selectedAnswer;
  bool _celebrating = false;
  bool _isPaused = false;
  bool _hourglassActive = false;
  Timer? _hourglassTimer;
  int? _wandTipAnswer;

  late AnimationController _multiplierController;

  Timer? _timer;
  int _timeLeft = 0;
  UniqueKey? _bonusTriggerKey;
  int _bonusSeconds = 0;

  // ── Level configuration ────────────────────────────────────────────────────
  int get _timeLimit {
    if (widget.level <= 1) return 15;
    if (widget.level <= 3) return 12;
    if (widget.level <= 5) return 10;
    if (widget.level <= 7) return 8;
    if (widget.level <= 9) return 7;
    return 6;
  }

  List<String> get _availableOperators {
    if (widget.level == 1) return ['+'];
    if (widget.level == 2) return ['-', '+'];
    if (widget.level == 3) return ['+', '-'];
    if (widget.level == 4) return ['×'];
    if (widget.level == 5) return ['×', '+'];
    if (widget.level == 6) return ['÷'];
    if (widget.level == 7) return ['÷', '×'];
    if (widget.level == 8) return ['+', '-', '×'];
    if (widget.level == 9) return ['+', '-', '×', '÷'];
    return ['+', '-', '×', '÷'];
  }

  int get _maxNumber {
    if (widget.level == 1) return 5;
    if (widget.level == 2) return 10;
    if (widget.level == 3) return 15;
    if (widget.level == 4) return 5; // tables of small 1-5
    if (widget.level == 5) return 9; // tables of 1-9
    if (widget.level == 6) return 20; // div table results
    if (widget.level == 7) return 30;
    if (widget.level == 8) return 40;
    if (widget.level == 9) return 50;
    return 80;
  }

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _generateQuestion();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Obtenemos el perfil activo de manera sincrónica usando read
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['math'] ?? false;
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
          title: '¡Resuelve la Operación!',
          description: 'Observa los números en el centro de tu pantalla.',
          visual: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('2 + 3 = ?', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
              SizedBox(height: 10),
              Icon(Icons.visibility, size: 40, color: Colors.blueAccent),
            ],
          ),
        ),
        InstructionStep(
          title: 'Elige la Respuesta',
          description: 'Revisa las opciones abajo y toca el número correcto.',
          visual: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                child: const Text('4', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
               const SizedBox(width: 10),
               Stack(
                 alignment: Alignment.center,
                 children: [
                   Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(color: Colors.green.shade300, borderRadius: BorderRadius.circular(10)),
                    child: const Text('5', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))),
                   const Positioned(bottom: -10, right: -10, child: Icon(Icons.touch_app, size: 30, color: Colors.amber)),
                 ],
               ),
            ],
          ),
        ),
        const InstructionStep(
          title: '¡No dejes que el tiempo acabe!',
          description: 'Si tienes dudas, no tardes tanto o perderás una vida.',
          visual: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer, size: 50, color: Colors.redAccent),
              SizedBox(width: 20),
              Icon(Icons.favorite, size: 40, color: Colors.red),
              Icon(Icons.favorite_border, size: 40, color: Colors.grey),
            ],
          ),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'math');
        }
      }
    });
  }

  @override
  void dispose() {
    _multiplierController.dispose();
    _timer?.cancel();
    _hourglassTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = _timeLimit;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_isPaused || _hourglassActive) return; // Pausa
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
    if (_answered) return;
    _consecutiveErrors++;
    _triggerError();
    
    // Restart timer for same question
    if (_lives > 0) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) _startTimer();
      });
    }
  }

  void _triggerError() {
    // Escudo Protector
    final activePower = ref.read(activePowerUpProvider);
    if (activePower == 'shield') {
      ref.read(profilesProvider.notifier).useItem(ref.read(activeProfileProvider)!.id, 'shield');
      ref.read(activePowerUpProvider.notifier).state = null;
      ref.read(sfxProvider.notifier).playIndependentSfx(AppAssets.sfxShieldImpact);
      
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
      _errorCount++;
      if (_lives > 0) _lives--;
      ref.read(gameStreakProvider.notifier).resetStreak();
    });
    if (_lives == 0) {
      _timer?.cancel();
      _handleGameOver();
    }
  }

  void _generateQuestion({bool isNext = false}) {
    _operator = _availableOperators[_rng.nextInt(_availableOperators.length)];
    final max = _maxNumber;

    switch (_operator) {
      case '+':
        _a = _rng.nextInt(max) + 1;
        _b = _rng.nextInt(max) + 1;
        _correctAnswer = _a + _b;
        break;
      case '-':
        _a = _rng.nextInt(max) + 1;
        _b = _rng.nextInt(_a) + 1;
        _correctAnswer = _a - _b;
        break;
      case '×':
        _a = _rng.nextInt(9) + 1;
        _b = _rng.nextInt(9) + 1;
        _correctAnswer = _a * _b;
        break;
      case '÷':
        // Guarantee clean division
        _b = _rng.nextInt(9) + 1;
        _correctAnswer = _rng.nextInt(9) + 1;
        _a = _b * _correctAnswer;
        break;
    }

    final Set<int> opts = {_correctAnswer};
    while (opts.length < 4) {
      int wrong = _correctAnswer + _rng.nextInt(11) - 5;
      if (wrong >= 0 && wrong != _correctAnswer) opts.add(wrong);
    }
    _options = opts.toList()..shuffle(_rng);
    _answered = false;
    if (isNext) _consecutiveErrors = 0;
    _selectedAnswer = null;
    _wandTipAnswer = null;
    _startTimer();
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

  void _onAnswer(int answer) {
    if (_answered || _isPaused) return;
    _timer?.cancel();
    setState(() {
      _answered = true;
      _selectedAnswer = answer;
      if (answer == _correctAnswer) {
        SoundManager.playSuccess();
        ref.read(gameStreakProvider.notifier).addHit(context);
        _sessionScore += 10 * _multiplier;
        if (_multiplier < 5) _multiplier++;
        _timeLeft += 3; // +3s por acierto
        _bonusSeconds = 3;
        _bonusTriggerKey = UniqueKey();
        _consecutiveErrors = 0;
        Future.delayed(const Duration(milliseconds: 900), _next);
      } else {
        _multiplier = 1;
        _consecutiveErrors++;
        _triggerError();
        // Allow retry
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) {
            setState(() {
              _answered = false;
              _selectedAnswer = null;
              _startTimer();
            });
          }
        });
      }
    });
  }

  void _addPointsToProfile() {
    final isMultiplayer = ref.read(isMultiplayerModeProvider);
    final profiles = ref.read(profilesProvider);
    if (!isMultiplayer) {
      final currentProfile = ref.read(activeProfileProvider);
      if (currentProfile != null) ref.read(profilesProvider.notifier).updateScore(currentProfile.id, _sessionScore);
    } else {
      final currentTurn = ref.read(currentPlayerTurnProvider);
      if (currentTurn == 0) {
        ref.read(player1ScoreProvider.notifier).state = _sessionScore;
        ref.read(profilesProvider.notifier).updateScore(profiles[0].id, _sessionScore);
      } else {
        ref.read(player2ScoreProvider.notifier).state = _sessionScore;
        ref.read(profilesProvider.notifier).updateScore(profiles[1].id, _sessionScore);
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
          context, MaterialPageRoute(builder: (_) => MathGameScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const MathGameScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onLevelComplete() {
    _timer?.cancel();
    _addPointsToProfile();
    setState(() => _celebrating = true);

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'math', widget.level + 1);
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
            onNextLevel: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MathGameScreen(level: widget.level + 1))),
          );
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
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MathGameScreen(level: widget.level)));
              },
            );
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
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MathGameScreen(level: widget.level + 1)));
              },
            );
        }
      }
    });
  }

  String get _levelLabel {
    if (widget.level <= 2) {
      return 'Suma y Resta';
    }
    if (widget.level <= 4) {
      return 'Multiplicación';
    }
    if (widget.level <= 6) {
      return 'División';
    }
    return 'Surtido';
  }

  @override
  Widget build(BuildContext context) {
    final isMultiplayer = ref.watch(isMultiplayerModeProvider);
    final profiles = ref.watch(profilesProvider);
    final currentTurn = ref.watch(currentPlayerTurnProvider);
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
          backgroundColor: Colors.orange.shade50,
          appBar: AppBar(
            title: Text(isMultiplayer
                ? 'Calcula – Turno de ${currentProfile?.name ?? ''}'
                : 'Calcula – Nivel ${widget.level} ($_levelLabel)'),
            backgroundColor:
                isMultiplayer ? Colors.deepPurpleAccent : Colors.orange.shade600,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final shouldPop = await GameNotification.showExitConfirmation(context);
                if (shouldPop && context.mounted) Navigator.of(context).pop();
              },
            ),
            actions: [
            AnimatedMultiplierBadge(multiplier: _multiplier, controller: _multiplierController),
            IconButton(
              icon: const Icon(Icons.help_outline, size: 28),
              onPressed: _showInstructions,
            ),
            if (_consecutiveErrors >= 2)
              IconButton(
                icon: SvgPicture.asset(AppAssets.objLightbulb, width: 28, height: 28),
                onPressed: () => GameNotification.showTip(context: context, tip: _getTip()),
              ),
            IconButton(
              icon: const Icon(Icons.pause, size: 28),
              onPressed: () {
                if (!_celebrating && _lives > 0) {
                  setState(() => _isPaused = true);
                }
              },
            ),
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
                  ),
                  const SizedBox(height: 24),
                  Text('$_a $_operator $_b = ?',
                      style: const TextStyle(
                          fontSize: 52, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Calculamos un ancho adecuado
                        final isWide = constraints.maxWidth > 500;
                        final itemWidth = isWide ? 220.0 : (constraints.maxWidth - 12) / 2;

                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: _options.map((opt) {
                            Color btnColor;
                            if (!_answered) {
                              btnColor = Colors.white;
                            } else if (opt == _correctAnswer) {
                              btnColor = Colors.green.shade300;
                            } else if (opt == _selectedAnswer) {
                              btnColor = Colors.red.shade300;
                            } else {
                              btnColor = Colors.white;
                            }
                            
                            bool isTip = _wandTipAnswer == opt;

                            return SizedBox(
                              width: itemWidth,
                              height: isWide ? 80 : 70, // Alto fijo que previene colapso vertical en rotación
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: btnColor,
                                  side: isTip ? const BorderSide(color: Colors.yellowAccent, width: 4) : null,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  elevation: 4,
                                ),
                                onPressed: () => _onAnswer(opt),
                                child: Text('$opt',
                                    style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87)),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
            PauseOverlay(
              isPaused: _isPaused,
              onResume: () => setState(() => _isPaused = false),
              onMenu: () => Navigator.pop(context),
            ),
            if (_errorCount > 0)
              FailureFlash(key: ValueKey('math_fail_$_errorCount')),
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
                    } else if (next == 'hourglass') {
                      _activateHourglass();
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
    ref.read(sfxProvider.notifier).playIndependentSfx(AppAssets.sfxMagicWand);

    setState(() {
      _wandTipAnswer = _correctAnswer;
    });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _wandTipAnswer = null);
    });
  }

  void _activateHourglass() {
    if (_hourglassActive) return;
    
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;

    ref.read(profilesProvider.notifier).useItem(profile.id, 'hourglass');
    ref.read(activePowerUpProvider.notifier).state = null;
    ref.read(sfxProvider.notifier).playIndependentSfx(AppAssets.sfxHourglass);

    setState(() => _hourglassActive = true);
    
    _hourglassTimer?.cancel();
    _hourglassTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _hourglassActive = false);
    });
  }
  String _getTip() {
    switch (_operator) {
      case '+':
        return 'Cuenta con tus dedos: ¡$_a y $_b juntos son $_correctAnswer!';
      case '-':
        return 'Si a $_a le quitas $_b, te quedan $_correctAnswer.';
      case '×':
        return 'Multiplicar es sumar varias veces. $_a multiplicado por $_b es igual a $_correctAnswer.';
      default: // ÷
        return '¿Cuántas veces cabe el $_b en el $_a? ¡Cabe $_correctAnswer veces!';
    }
  }
}
