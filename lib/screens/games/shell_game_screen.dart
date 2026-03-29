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
import '../../utils/sound_manager.dart';
import '../../widgets/game_top_bar.dart';
import '../../utils/app_assets.dart';
import '../../widgets/game_instructions_dialog.dart';

class ShellGameScreen extends ConsumerStatefulWidget {
  final int level;
  const ShellGameScreen({super.key, required this.level});

  @override
  ConsumerState<ShellGameScreen> createState() => _ShellGameScreenState();
}

enum ShellGameState { 
  idle, 
  showingBall, 
  hidingBall, 
  swapping, 
  waitingForSelection, 
  revealing,
  roundTransition 
}

class _ShellGameScreenState extends ConsumerState<ShellGameScreen> with TickerProviderStateMixin {
  final Random _rng = Random();

  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  int _questionsAnswered = 0;
  static const int _totalQuestions = 5;

  bool _celebrating = false;
  bool _isPaused = false;
  int _consecutiveErrors = 0;
  bool _showingTip = false;
  Timer? _tipTimer;

  late int _numCups;
  late int _numSwaps;
  late int _swapDurationMs;
  
  ShellGameState _gameState = ShellGameState.idle;

  // Holds which cup index is at which spot index
  late List<int> _cupAtSpot;
  // Inverse mapping: where is cup X?
  late List<int> _spotOfCup;

  int _ballCupIndex = 0;
  int? _selectedCupIndex;

  late AnimationController _multiplierController;

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _setupDifficulty();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.level == 1) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['shell'] ?? false;
          if (!hasShown) {
             _showInstructions(isFirstTime: true);
             return;
          }
        } else {
           _showInstructions(isFirstTime: true);
           return;
        }
      }
      _startRound();
    });
  }

  void _showInstructions({bool isFirstTime = false}) {
    if (_celebrating) return;
    
    setState(() => _isPaused = true);
    GameInstructionsDialog.show(
      context: context,
      steps: [
        const InstructionStep(
          title: '¿Dónde está?',
          description: 'Fíjate bien en qué sombrero mágico se esconde el conejo.',
          visual: Icon(Icons.visibility, size: 80, color: Colors.indigoAccent),
        ),
        const InstructionStep(
          title: 'Sigue el Sombrero',
          description: '¡Los sombreros darán vueltas! No le quites el ojo de encima al correcto y tócalo cuando se detengan.',
          visual: Icon(Icons.swap_horiz, size: 80, color: Colors.orangeAccent),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'shell');
        }
      }
      if (_gameState == ShellGameState.idle) {
        _startRound();
      }
    });
  }

  @override
  void dispose() {
    _multiplierController.dispose();
    _tipTimer?.cancel();
    super.dispose();
  }

  void _setupDifficulty() {
    _numCups = 2 + (widget.level >= 2 ? 1 : 0) + (widget.level >= 5 ? 1 : 0) + (widget.level >= 8 ? 1 : 0);
    if (_numCups > 6) _numCups = 6;

    // Level 1: 5 swaps. Level 10: 25 swaps.
    _numSwaps = 4 + (widget.level * 2);
    // Level 1: 800ms. Level 10: 250ms.
    _swapDurationMs = max(250, 850 - widget.level * 60);
  }

  void _startRound() {
    if (!mounted) return;
    setState(() {
      _cupAtSpot = List.generate(_numCups, (i) => i);
      _spotOfCup = List.generate(_numCups, (i) => i);
      _ballCupIndex = _rng.nextInt(_numCups);
      _selectedCupIndex = null;
      _gameState = ShellGameState.showingBall;
    });

    _sequence();
  }

  Future<void> _sequence() async {
    // 1. Mostrar bolita (vaso sube)
    if (!mounted) return;
    setState(() => _gameState = ShellGameState.showingBall);
    await Future.delayed(const Duration(milliseconds: 1800));
    
    // 2. Ocultar bolita (vaso baja)
    if (!mounted) return;
    setState(() => _gameState = ShellGameState.hidingBall);
    await Future.delayed(const Duration(milliseconds: 800));

    // 3. Mezclar vasos
    if (!mounted) return;
    setState(() => _gameState = ShellGameState.swapping);
    
    // Perform swaps in sequence
    for (int i = 0; i < _numSwaps; i++) {
      if (!mounted) return;
      while (_isPaused) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (!mounted) return;
      }
      _doSwap();
      // Wait for the animation to complete plus a tiny buffer
      await Future.delayed(Duration(milliseconds: _swapDurationMs + 80));
    }
    
    if (!mounted) return;
    while (_isPaused) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
    }
    // 4. Esperar selección del usuario
    setState(() => _gameState = ShellGameState.waitingForSelection);
  }

  void _doSwap() {
    // Ensure we pick two DIFFERENT spots
    int spotA = _rng.nextInt(_numCups);
    int spotB = _rng.nextInt(_numCups);
    while (spotB == spotA) {
      spotB = _rng.nextInt(_numCups);
    }
    
    int cupA = _cupAtSpot[spotA];
    int cupB = _cupAtSpot[spotB];

    setState(() {
      // Swap the cups occupying these spots
      _cupAtSpot[spotA] = cupB;
      _cupAtSpot[spotB] = cupA;
      // Update individual cup tracking
      _spotOfCup[cupA] = spotB;
      _spotOfCup[cupB] = spotA;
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
          context, MaterialPageRoute(builder: (_) => ShellGameScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const ShellGameScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onCupTap(int cupIndex) async {
    if (_gameState != ShellGameState.waitingForSelection || _isPaused) return;

    bool correct = cupIndex == _ballCupIndex;

    setState(() {
      _gameState = ShellGameState.revealing;
      _selectedCupIndex = cupIndex;
      
      if (correct) {
        SoundManager.playSuccess();
        _sessionScore += 10 * _multiplier;
        if (_multiplier < 5) _multiplier++;
      } else {
        SoundManager.playError();
        _multiplier = 1;
        _consecutiveErrors++;
        _errorCount++;
        if (_lives > 0) _lives--;
      }
      if (correct) _consecutiveErrors = 0;
    });

    // Wait to show the reveal animation
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    if (!correct && _lives == 0) {
      _handleGameOver();
      return;
    }

    setState(() {
      if (correct) {
        _questionsAnswered++;
      }
      _gameState = ShellGameState.roundTransition;
    });

    if (correct && _questionsAnswered >= _totalQuestions) {
      _onLevelComplete();
    } else {
      _startRound();
    }
  }

  void _onLevelComplete() {
    setState(() => _celebrating = true);
    _addPointsToProfile();
    
    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'shell', widget.level + 1);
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
            onNextLevel: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ShellGameScreen(level: widget.level + 1))),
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
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ShellGameScreen(level: widget.level)));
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
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ShellGameScreen(level: widget.level + 1)));
              },
            );
        }
      }
    });
  }

  Widget _buildCupVisual() {
    return SvgPicture.asset(
      AppAssets.objMagicHat,
      width: 80,
      height: 100,
      fit: BoxFit.contain,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_gameState == ShellGameState.idle) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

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
          backgroundColor: Colors.teal.shade50,
          appBar: AppBar(
            title: Text(isMultiplayer ? '¿Dónde está? – ${currentProfile?.name ?? ''}' : '¿Dónde está? – Nivel ${widget.level}'),
            backgroundColor: Colors.teal.shade400,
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
                  onPressed: _showShellTip,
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
                    timeLeft: 0,
                    lives: _lives,
                    score: _sessionScore,
                    hasTimer: false,
                    currentLevel: widget.level,
                  ),
                  const SizedBox(height: 12),
                  Text('Ronda ${_questionsAnswered + 1} de $_totalQuestions', style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 24),
                  const Text('¡Observa bien!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.teal)),
                  
                  const SizedBox(height: 20),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: LayoutBuilder(
                        builder: (ctx, constraints) {
                          // Layout logic
                          int cols = _numCups > 4 ? 3 : (_numCups > 2 ? 3 : 2);
                          int rows = _numCups > 3 ? 2 : 1;

                          double cellWidth = constraints.maxWidth / cols;
                          double cellHeight = constraints.maxHeight / rows;

                          const double cupWidth = 90;
                          const double cupHeight = 110;
                          const double ballSize = 42;

                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // 1. EL BALÓN (Sólo se muestra cuando corresponde)
                              ...() {
                                bool showBall = _gameState == ShellGameState.showingBall || _gameState == ShellGameState.revealing;
                                if (!showBall) return <Widget>[];

                                int ballSpot = _spotOfCup[_ballCupIndex];
                                int row = ballSpot ~/ cols;
                                int col = ballSpot % cols;
                                
                                double left = col * cellWidth + (cellWidth - ballSize) / 2;
                                double top = row * cellHeight + (cellHeight - ballSize) / 2 + 35; 
                                
                                return <Widget>[
                                    Positioned(
                                      key: const ValueKey('ball_visual'),
                                      left: left,
                                      top: top - 10, // Adjust for rabbit height
                                      child: SvgPicture.asset(
                                        AppAssets.animalRabbit,
                                        width: ballSize,
                                        height: ballSize,
                                      ),
                                    )
                                  ];
                                }(),
                              
                              // 2. LOS VASOS (Siempre presentes)
                              ...List.generate(_numCups, (cupIndex) {
                                int spot = _spotOfCup[cupIndex];
                                int row = spot ~/ cols;
                                int col = spot % cols;

                                 bool isLifted = false;
                                 if (_gameState == ShellGameState.showingBall && cupIndex == _ballCupIndex) isLifted = true;
                                 if (_gameState == ShellGameState.revealing && (cupIndex == _selectedCupIndex || cupIndex == _ballCupIndex)) isLifted = true;
                                 if (_showingTip && cupIndex == _ballCupIndex) isLifted = true;

                                double baseLeft = col * cellWidth + (cellWidth - cupWidth) / 2;
                                double baseTop = row * cellHeight + (cellHeight - cupHeight) / 2;
                                double liftOffset = isLifted ? -70.0 : 0.0;

                                return AnimatedPositioned(
                                  key: ValueKey('cup_entity_$cupIndex'),
                                  duration: Duration(milliseconds: _gameState == ShellGameState.swapping ? _swapDurationMs : 500),
                                  curve: _gameState == ShellGameState.swapping ? Curves.easeInOutQuad : Curves.elasticOut,
                                  left: baseLeft,
                                  top: baseTop + liftOffset,
                                  child: GestureDetector(
                                    onTap: () => _onCupTap(cupIndex),
                                    behavior: HitTestBehavior.opaque,
                                    child: Container(
                                      width: cupWidth,
                                      height: cupHeight,
                                      color: Colors.transparent, // Ensure full hit area
                                      child: _buildCupVisual(),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          );
                        },
                      ),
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
              FailureFlash(key: ValueKey('shell_fail_$_errorCount')),
          ],
        ),
      ),
    ),
   );
  }
  void _showShellTip() {
    if (_isPaused || _celebrating || _gameState != ShellGameState.waitingForSelection) return;

    setState(() {
      _showingTip = true;
    });

    GameNotification.showTip(
      context: context,
      tip: "¡Presta mucha atención! El conejo está debajo de este sombrero."
    );

    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _showingTip = false);
    });
  }
}
