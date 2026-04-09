import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/celebration_overlay.dart';
import '../../widgets/animated_multiplier_badge.dart';
import '../../widgets/game_top_bar.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/game_instructions_dialog.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../../utils/sound_manager.dart';
import '../../utils/app_assets.dart';
import '../../widgets/power_up_bar.dart';

class CountingGameScreen extends ConsumerStatefulWidget {
  final int level;
  const CountingGameScreen({super.key, required this.level});

  @override
  ConsumerState<CountingGameScreen> createState() => _CountingGameScreenState();
}

class _CountingGameScreenState extends ConsumerState<CountingGameScreen>
    with TickerProviderStateMixin {
  final Random _rng = Random();

  int _correctAnswer = 0;
  List<int> _options = [];
  String _assetPath = '';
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

  late AnimationController _multiplierController;

  Timer? _timer;
  int _timeLeft = 0;
  bool get _hasTimer => widget.level >= 7;
  int get _timeLimit {
    if (widget.level == 7) return 10;
    if (widget.level == 8) return 8;
    if (widget.level == 9) return 7;
    return 6;
  }

  final List<String> _objects = [
    AppAssets.foodApple,
    AppAssets.uiScoreStar,
    AppAssets.animalFish,
    AppAssets.natureFlowerRose,
    AppAssets.animalButterfly,
    AppAssets.uiBalloon,
    AppAssets.foodDonut,
    AppAssets.animalChick,
    AppAssets.natureFlowerPink,
    AppAssets.foodGrapesPurple,
    AppAssets.animalCaterpillar,
    AppAssets.objRocket,
    AppAssets.foodIceCream,
    AppAssets.objSoccerBall,
    AppAssets.foodBurger,
    AppAssets.foodPizza,
    AppAssets.foodCake,
    AppAssets.foodCookie,
    AppAssets.foodWatermelon,
    AppAssets.foodPineapple,
    AppAssets.foodKiwi,
    AppAssets.foodAvocado,
    AppAssets.foodCorn,
    AppAssets.foodCarrot,
    AppAssets.animalLion,
    AppAssets.animalTiger,
    AppAssets.animalPanda,
    AppAssets.animalWolf,
    AppAssets.animalOwl,
    AppAssets.animalFrog,
    AppAssets.animalDragon,
    AppAssets.objAirplane,
    AppAssets.objSailboat,
    AppAssets.objUfoSpaceship,
    AppAssets.objCastle,
    AppAssets.objFerrisWheel,
    AppAssets.objGuitar,
    AppAssets.objPuzzlePiece,
    AppAssets.objTeddyBear,
    AppAssets.objRobot,
    AppAssets.objLightbulb,
    AppAssets.objBell,
    AppAssets.objDiamond,
    AppAssets.objMoneyBag,
    AppAssets.objGift,
    AppAssets.uiCelebrationParty,
  ];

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
          final hasShown = activeProfile.tutorialsShown['counting'] ?? false;
          if (!hasShown) {
            _showInstructions(isFirstTime: true);
          }
        } else {
           // Fallback en caso de no haber perfil cargado aún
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
        InstructionStep(
          title: '¿Qué ves?',
          description: 'Busca los objetos iguales a la figura del centro.',
          visual: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.search, size: 100, color: Colors.blueAccent),
              Positioned(
                top: 40,
                child: SvgPicture.asset(AppAssets.foodApple, width: 40),
              ),
            ],
          ),
        ),
        InstructionStep(
          title: '¡Cuéntalos!',
          description: 'Señala uno por uno para saber cuántos hay.',
          visual: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildInstructionApple('1', Colors.red),
              const SizedBox(width: 10),
              _buildInstructionApple('2', Colors.orange),
              const SizedBox(width: 10),
              _buildInstructionApple('3', Colors.green),
            ],
          ),
        ),
        InstructionStep(
          title: 'Toca la respuesta',
          description: 'Selecciona el número correcto en los botones de abajo.',
          visual: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.green.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('3', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const Positioned(
                bottom: -20,
                right: -20,
                child: Icon(Icons.touch_app, size: 60, color: Colors.amber),
              ),
            ],
          ),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'counting');
        }
      }
    });
  }

  Widget _buildInstructionApple(String number, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(AppAssets.foodApple, width: 40),
        const SizedBox(height: 4),
        Text(number, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hourglassTimer?.cancel();
    _multiplierController.dispose();
    super.dispose();
  }

  int get _maxNumber {
    if (widget.level == 1) return 3;
    if (widget.level == 2) return 5;
    if (widget.level == 3) return 8;
    if (widget.level == 4) return 10;
    if (widget.level == 5) return 12;
    if (widget.level == 6) return 15;
    if (widget.level == 7) return 18;
    if (widget.level == 8) return 20;
    if (widget.level == 9) return 25;
    return 30;
  }

  int get _optionCount => widget.level <= 3 ? 3 : 4;

  void _generateQuestion() {
    final max = _maxNumber;
    _correctAnswer = _rng.nextInt(max) + 1;
    _assetPath = _objects[_rng.nextInt(_objects.length)];

    final Set<int> opts = {_correctAnswer};
    while (opts.length < _optionCount) {
      int wrong = _correctAnswer + _rng.nextInt(7) - 3;
      if (wrong >= 1 && wrong <= max + 2 && wrong != _correctAnswer) {
        opts.add(wrong);
      }
    }
    _options = opts.toList()..shuffle(_rng);
    _answered = false;
    _selectedAnswer = null;
    if (_hasTimer) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = _timeLimit;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_isPaused || _hourglassActive) return;
      setState(() => _timeLeft--);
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
    
    // Restart timer/game state for same question
    if (_lives > 0) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            _answered = false;
            _selectedAnswer = null;
            if (_hasTimer) _startTimer();
          });
        }
      });
    }
  }

  void _triggerError() {
    // Lógica de Escudo Protector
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
      _errorCount++;
      if (_lives > 0) _lives--;
      ref.read(gameStreakProvider.notifier).resetStreak();
    });
    if (_lives == 0) {
      _timer?.cancel();
      _handleGameOver();
    }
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
        _timeLeft += 3; // +3s bonus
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
              if (_hasTimer) _startTimer();
            });
          }
        });
      }
    });
  }

  void _next() {
    if (!mounted) return;
    setState(() {
      _questionsAnswered++;
      if (_questionsAnswered >= _totalQuestions) {
        _onLevelComplete();
      } else {
        _generateQuestion();
      }
    });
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
          context, MaterialPageRoute(builder: (_) => CountingGameScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const CountingGameScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onLevelComplete() {
    _timer?.cancel();
    _addPointsToProfile();
    setState(() => _celebrating = true);

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'counting', widget.level + 1);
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
                  builder: (_) => CountingGameScreen(level: widget.level + 1))),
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
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CountingGameScreen(level: widget.level)));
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
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          CountingGameScreen(level: widget.level + 1)));
            },
          );
        }
      }
    });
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
          backgroundColor: Colors.blue.shade50,
          appBar: AppBar(
            title: Text(isMultiplayer
                ? 'Cuenta y Gana – Turno de ${currentProfile?.name ?? ''}'
                : 'Cuenta y Gana – Nivel ${widget.level}'),
            backgroundColor:
                isMultiplayer ? Colors.deepPurpleAccent : Colors.blue.shade400,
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
                      lives: _lives,
                      score: _sessionScore,
                      hasTimer: _hasTimer,
                      currentLevel: widget.level,
                    ),
                    const SizedBox(height: 16),
                    const Text('¿Cuántos hay?',
                        style: TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: LayoutBuilder(
                          builder: (ctx, constraints) {
                            int cols = _correctAnswer <= 5
                                ? 5
                                : (_correctAnswer <= 10 ? 5 : 7);
                            double itemSize =
                                (constraints.maxWidth - (cols - 1) * 6) / cols;
                            itemSize = itemSize.clamp(30.0, 60.0);
                            return Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: List.generate(
                                  _correctAnswer,
                                  (_) => SizedBox(
                                        width: itemSize,
                                        height: itemSize,
                                        child: SvgPicture.asset(_assetPath),
                                      )),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6.0),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: btnColor,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 18),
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
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              if (_errorCount > 0)
                FailureFlash(key: ValueKey('cn_fail_$_errorCount')),
              PauseOverlay(
                isPaused: _isPaused,
                onResume: () => setState(() => _isPaused = false),
                onMenu: () => Navigator.pop(context),
              ),
              // Poderes
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Consumer(builder: (context, ref, child) {
                    // Escuchar cambios de poder para el Reloj de Arena
                    ref.listen(activePowerUpProvider, (prev, next) {
                      if (next == 'hourglass') {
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

  void _activateHourglass() {
    if (_hourglassActive) return;
    
    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;

    ref.read(profilesProvider.notifier).useItem(profile.id, 'hourglass');
    ref.read(activePowerUpProvider.notifier).state = null;
    ref.read(sfxProvider.notifier).playIndependentSfx('audio/hourglass.wav');

    setState(() => _hourglassActive = true);
    
    _hourglassTimer?.cancel();
    _hourglassTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _hourglassActive = false);
    });
  }
  String _getTip() {
    return '¡Señala cada objeto con tu dedo mientras cuentas! Hay exactamente $_correctAnswer objetos.';
  }
}
