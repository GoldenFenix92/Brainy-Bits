import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/animated_multiplier_badge.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../../widgets/game_top_bar.dart';
import '../../utils/sound_manager.dart';
import '../../utils/app_assets.dart';
import '../../widgets/game_instructions_dialog.dart';

class GameScreen extends ConsumerStatefulWidget {
  final int level;
  const GameScreen({super.key, required this.level});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> with SingleTickerProviderStateMixin {
  List<String> cards = [];
  List<bool> flipped = [];
  List<bool> matched = [];
  
  int? firstIndex;
  int? secondIndex;
  bool isProcessing = false;
  bool isPreviewing = true;
  bool isPaused = false;
  
  int sessionScore = 0;
  int multiplier = 1;
  double lives = 5.0;
  int _consecutiveErrors = 0;

  late AnimationController _multiplierController;

  final List<String> availableImages = [
    AppAssets.animalDog, AppAssets.animalCat, AppAssets.animalHamster, AppAssets.animalHamster,
    AppAssets.animalRabbit, AppAssets.animalFox, AppAssets.animalBear, AppAssets.animalPanda,
    AppAssets.animalKoala, AppAssets.animalTiger, AppAssets.animalLion, AppAssets.animalCow,
    AppAssets.animalPig, AppAssets.animalFrog, AppAssets.animalMonkey, AppAssets.animalChick,
    AppAssets.animalDuck, AppAssets.animalEagle, AppAssets.animalOwl, AppAssets.animalBat,
    AppAssets.animalWolf, AppAssets.animalBoar, AppAssets.animalCow, AppAssets.animalUnicorn,
    AppAssets.animalBee, AppAssets.animalCaterpillar, AppAssets.animalButterfly, AppAssets.animalSnail,
    AppAssets.animalLadybug, AppAssets.animalAnt, AppAssets.animalSpider, AppAssets.animalCricket,
    AppAssets.animalScorpion, AppAssets.animalTurtle, AppAssets.animalSnake, AppAssets.animalLizard,
    AppAssets.animalOctopus, AppAssets.animalSquid, AppAssets.animalShrimp, AppAssets.animalCrab,
    AppAssets.animalBlowfish, AppAssets.animalFish, AppAssets.animalDolphin, AppAssets.animalWhale,
    AppAssets.animalShark, AppAssets.animalCrocodile, AppAssets.animalTiger, AppAssets.animalGorilla,
    AppAssets.animalOrangutan, AppAssets.animalMammoth, AppAssets.animalElephant, AppAssets.animalHippo,
    AppAssets.animalRhino, AppAssets.animalCamel, AppAssets.animalKangaroo, AppAssets.animalTurkey,
    AppAssets.animalParrot, AppAssets.animalSwan, AppAssets.animalFlamingo, AppAssets.animalSheep,
    AppAssets.animalChickYellow
  ];

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _setupGame();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['memory'] ?? false;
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
    // If the game has already progressed or is checking cards, don't interrupt
    if (sessionScore > 0 && !isFirstTime) return; 
    
    setState(() => isPaused = true);
    GameInstructionsDialog.show(
      context: context,
      steps: [
        const InstructionStep(
          title: 'Memorama',
          description: '¡Fíjate bien! Tienes unos segundos para memorizar dónde están los dibujos.',
          visual: Icon(Icons.visibility, size: 80, color: Colors.blueAccent),
        ),
        const InstructionStep(
          title: 'Encuentra las Parejas',
          description: 'Toca dos tarjetas buscando encontrar las que son exactamente iguales.',
          visual: Icon(Icons.content_copy, size: 80, color: Colors.orangeAccent),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'memory');
        }
      }
    });
  }

  @override
  void dispose() {
    _multiplierController.dispose();
    super.dispose();
  }

  int get pairsCount {
    List<int> pairsByLevel = [2, 3, 4, 5, 6, 7, 8, 10, 12, 14];
    int idx = widget.level - 1;
    if (idx < 0) idx = 0;
    if (idx > 9) idx = 9;
    return pairsByLevel[idx];
  }

  void _setupGame() {
    int pCount = pairsCount;
    final List<String> pool = [...availableImages]..shuffle();
    List<String> selected = pool.take(pCount).toList();
    cards = [...selected, ...selected];
    cards.shuffle();
    
    flipped = List<bool>.filled(cards.length, true);
    matched = List<bool>.filled(cards.length, false);
    isPreviewing = true;
    lives = 5.0;
    multiplier = 1;
    _consecutiveErrors = 0;

    int previewSecs = widget.level <= 3 ? 3 : widget.level <= 7 ? 4 : 5;
    Future.delayed(Duration(seconds: previewSecs), () {
      if (mounted) {
        setState(() {
          flipped = List<bool>.filled(cards.length, false);
          isPreviewing = false;
        });
      }
    });
  }

  void _onCardTap(int index) {
    if (isProcessing || isPreviewing || flipped[index] || matched[index] || isPaused) return;

    setState(() {
      flipped[index] = true;
    });

    if (firstIndex == null) {
      firstIndex = index;
    } else {
      secondIndex = index;
      isProcessing = true;
      _checkMatch();
    }
  }

  int _errorCount = 0;

  void _checkMatch() async {
    if (cards[firstIndex!] == cards[secondIndex!]) {
      SoundManager.playSuccess();
      setState(() {
        sessionScore += (10 * multiplier);
        if (multiplier < 5) multiplier++;
      });
      matched[firstIndex!] = true;
      matched[secondIndex!] = true;
      _consecutiveErrors = 0;
      _resetSelection();
      
      if (!matched.contains(false)) {
        await Future.delayed(const Duration(milliseconds: 500));
        _handleWin();
      }
    } else {
      SoundManager.playError();
      setState(() {
        multiplier = 1;
        _consecutiveErrors++;
        _errorCount++;
        if (lives > 0) {
          if (pairsCount >= 5) {
            lives -= 0.5;
          } else {
            lives -= 1.0;
          }
        }
      });
      if (lives <= 0) {
        _handleGameOver();
        return;
      }
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          flipped[firstIndex!] = false;
          flipped[secondIndex!] = false;
        });
      }
      _resetSelection();
    }
  }

  void _resetSelection() {
    firstIndex = null;
    secondIndex = null;
    isProcessing = false;
  }

  void _handleGameOver() {
    _addPointsToProfile();
    GameNotification.showGameOver(
      context: context,
      level: widget.level,
      score: sessionScore,
      onRestartLevel: () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => GameScreen(level: widget.level)));
      },
      onRestartFromStart: () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GameScreen(level: 1)));
      },
      onMenu: () {
        Navigator.pop(context);
      },
    );
  }

  void _addPointsToProfile() {
    final isMultiplayer = ref.read(isMultiplayerModeProvider);
    final profiles = ref.read(profilesProvider);
    if (!isMultiplayer) {
      final currentProfile = ref.read(activeProfileProvider);
      if (currentProfile != null) {
        ref.read(profilesProvider.notifier).updateScore(currentProfile.id, sessionScore);
      }
    } else {
      final currentTurn = ref.read(currentPlayerTurnProvider);
      if (currentTurn == 0) {
        ref.read(player1ScoreProvider.notifier).state = sessionScore;
        ref.read(profilesProvider.notifier).updateScore(profiles[0].id, sessionScore);
      } else {
        ref.read(player2ScoreProvider.notifier).state = sessionScore;
        ref.read(profilesProvider.notifier).updateScore(profiles[1].id, sessionScore);
      }
    }
  }

  void _handleWin() {
    _addPointsToProfile();
    
    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'memory', widget.level + 1);
    }

    final isMultiplayer = ref.read(isMultiplayerModeProvider);
    final currentTurn = ref.read(currentPlayerTurnProvider);
    final profiles = ref.read(profilesProvider);
    
    if (!isMultiplayer) {
      GameNotification.showLevelComplete(
        context: context,
        level: widget.level,
        score: sessionScore,
        hasNextLevel: widget.level < 10,
        onMenu: () => Navigator.pop(context),
        onNextLevel: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => GameScreen(level: widget.level + 1))),
      );
    } else {
      if (currentTurn == 0) {
        GameNotification.showTurnChange(
          context: context,
          p1Name: profiles[0].name,
          sessionScore: sessionScore,
          p2Name: profiles[1].name,
          p2AvatarPath: profiles[1].localAvatarPath,
          p2AvatarUrl: profiles[1].avatarUrl,
          onNextTurn: () {
            ref.read(currentPlayerTurnProvider.notifier).state = 1;
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => GameScreen(level: widget.level)));
          },
        );
      } else {
        int p1Score = ref.read(player1ScoreProvider);
        int p2Score = sessionScore;
        GameNotification.showWinner(
          context: context,
          p1Name: profiles[0].name,
          p1Score: p1Score,
          p2Name: profiles[1].name,
          p2Score: p2Score,
          level: widget.level,
          hasNextLevel: widget.level < 10,
          onMenu: () => Navigator.pop(context),
          onNextLevel: () {
            ref.read(currentPlayerTurnProvider.notifier).state = 0;
            ref.read(player1ScoreProvider.notifier).state = 0;
            ref.read(player2ScoreProvider.notifier).state = 0;
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => GameScreen(level: widget.level + 1)));
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMultiplayer = ref.watch(isMultiplayerModeProvider);
    final profiles = ref.watch(profilesProvider);
    final currentTurn = ref.watch(currentPlayerTurnProvider);
    final currentProfile = isMultiplayer 
      ? (profiles.isNotEmpty ? profiles[currentTurn] : null)
      : ref.watch(activeProfileProvider);
      
    int columns = pairsCount <= 4 ? 2 : (pairsCount <= 6 ? 3 : 4);
    
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await GameNotification.showExitConfirmation(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isMultiplayer ? 'Memorama - P. ${currentProfile?.name ?? ''}' : 'Memorama - Niv ${widget.level}'), 
          backgroundColor: isMultiplayer ? Colors.deepPurpleAccent : Colors.blueAccent,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final shouldPop = await GameNotification.showExitConfirmation(context);
              if (shouldPop && context.mounted) Navigator.of(context).pop();
            },
          ),
        actions: [
          AnimatedMultiplierBadge(multiplier: multiplier, controller: _multiplierController),
          IconButton(
            icon: const Icon(Icons.help_outline, size: 28),
            onPressed: _showInstructions,
          ),
          if (_consecutiveErrors >= 2)
            IconButton(
              icon: SvgPicture.asset(AppAssets.objLightbulb, width: 28, height: 28),
              onPressed: _showMemoryTip,
            ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.pause, size: 28),
            onPressed: () {
              if(!isPreviewing && !isProcessing && lives > 0 && matched.contains(false)) {
                setState(() => isPaused = true);
              }
            },
          ),
        ],
      ),
      backgroundColor: Colors.blue.shade50,
      body: Stack(
        children: [
          Column(
            children: [
              GameTopBar(
                timeLeft: 0,
                lives: lives,
                score: sessionScore,
                hasTimer: false,
                currentLevel: widget.level,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      int rows = (cards.length / columns).ceil();
                      double safeMaxHeight = constraints.maxHeight - 20;
                      double widthPerItem = (constraints.maxWidth - (columns - 1) * 10) / columns;
                      double heightPerItem = (safeMaxHeight - (rows - 1) * 10) / rows;
                      double aspectRatio = widthPerItem / heightPerItem;

                      return GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: aspectRatio,
                        ),
                        itemCount: cards.length,
                        itemBuilder: (context, index) {
                          bool showCard = flipped[index] || matched[index];
                          return GestureDetector(
                            onTap: () => _onCardTap(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              decoration: BoxDecoration(
                                color: showCard ? Colors.white : Colors.blue.shade400,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.blue.shade700, width: showCard ? 2 : 0),
                                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))],
                              ),
                              child: Center(
                                child: showCard
                                    ? SvgPicture.asset(
                                        cards[index],
                                        width: columns > 3 ? 40 : 60,
                                        height: columns > 3 ? 40 : 60,
                                      )
                                    : SvgPicture.asset(
                                        AppAssets.uiGlowStar,
                                        width: columns > 3 ? 30 : 50,
                                        height: columns > 3 ? 30 : 50,
                                        colorFilter: ColorFilter.mode(
                                            Colors.white.withValues(alpha: 0.5),
                                            BlendMode.srcIn),
                                      ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          PauseOverlay(
            isPaused: isPaused,
            onResume: () => setState(() => isPaused = false),
            onMenu: () => Navigator.pop(context),
          ),
          if (_errorCount > 0)
            FailureFlash(key: ValueKey('fail_$_errorCount')),
        ],
      ),
    ),
   );
  }
  void _showMemoryTip() async {
    if (isProcessing || isPreviewing || isPaused) return;

    setState(() {
      isProcessing = true;
      // Flip all cards that are not already matched
      for (int i = 0; i < cards.length; i++) {
        if (!matched[i]) flipped[i] = true;
      }
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        // Hide only non-matched cards
        for (int i = 0; i < cards.length; i++) {
          if (!matched[i]) flipped[i] = false;
        }
        isProcessing = false;
        // Optional: clear consecutive errors after using tip? 
        // User didn't specify, but usually it helps to keep it showing if they still fail.
        // Let's keep it showing for now.
      });
    }
  }
}
