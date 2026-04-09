import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/celebration_overlay.dart';

import '../../widgets/animated_multiplier_badge.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../../widgets/game_instructions_dialog.dart';
import '../../utils/sound_manager.dart';
import '../../widgets/game_top_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/app_assets.dart';
import '../../widgets/power_up_bar.dart';

/// A scrambled-word game. The player sees an emoji + scrambled letters and
/// must arrange them into the correct word.
class WordOrderGameScreen extends ConsumerStatefulWidget {
  final int level;
  const WordOrderGameScreen({super.key, required this.level});

  @override
  ConsumerState<WordOrderGameScreen> createState() =>
      _WordOrderGameScreenState();
}

class _WordEntry {
  final String assetPath;
  final String word;
  const _WordEntry(this.assetPath, this.word);
}

class _WordOrderGameScreenState extends ConsumerState<WordOrderGameScreen>
    with TickerProviderStateMixin {
  final Random _rng = Random();

  // ── Word bank ─────────────────────────────────────────────────────────────
  static const List<_WordEntry> _pool = [
    _WordEntry(AppAssets.animalCat, 'GATO'),
    _WordEntry(AppAssets.natureMoon, 'LUNA'),
    _WordEntry(AppAssets.natureSun, 'SOL'),
    _WordEntry(AppAssets.animalFrog, 'RANA'),
    _WordEntry(AppAssets.animalFish, 'PEZ'),
    _WordEntry(AppAssets.natureHouse, 'CASA'),
    _WordEntry(AppAssets.animalCow, 'VACA'),
    _WordEntry(AppAssets.animalBear, 'OSO'),
    _WordEntry(AppAssets.objTrain, 'TREN'),
    _WordEntry(AppAssets.animalButterfly, 'MARIPOSA'),
    _WordEntry(AppAssets.foodStrawberry, 'FRESA'),
    _WordEntry(AppAssets.uiBalloon, 'GLOBO'),
    _WordEntry(AppAssets.animalDog, 'PERRO'),
    _WordEntry(AppAssets.animalChicken, 'POLLO'),
    _WordEntry(AppAssets.foodGrapes, 'UVAS'),
    _WordEntry(AppAssets.animalLion, 'LEON'),
    _WordEntry(AppAssets.animalEagle, 'AGUILA'),
    _WordEntry(AppAssets.animalGiraffe, 'JIRAFA'),
    _WordEntry(AppAssets.uiScoreStar, 'ESTRELLA'),
    _WordEntry(AppAssets.animalZebra, 'CEBRA'),
    _WordEntry(AppAssets.natureRainbow, 'ARCOIRIS'),
    _WordEntry(AppAssets.foodApple, 'MANZANA'),
    _WordEntry(AppAssets.animalPenguin, 'PINGÜINO'),
    _WordEntry(AppAssets.objGuitar, 'GUITARRA'),
    _WordEntry(AppAssets.animalButterfly, 'MARIPOSA'),
    _WordEntry(AppAssets.animalElephant, 'ELEFANTE'),
    _WordEntry(AppAssets.objTrumpet, 'TROMPETA'),
    _WordEntry(AppAssets.natureMountain, 'MONTAÑA'),
    _WordEntry(AppAssets.natureOceanWave, 'OCEANO'),
    _WordEntry(AppAssets.animalCrocodile, 'COCODRILO'),
    _WordEntry(AppAssets.animalPenguin, 'PINGÜINO'),
    _WordEntry(AppAssets.animalTurtle, 'TORTUGA'),
    _WordEntry(AppAssets.animalCamel, 'CAMELLO'),
    _WordEntry(AppAssets.animalDolphin, 'DELFIN'),
    _WordEntry(AppAssets.animalWhale, 'BALLENA'),
    _WordEntry(AppAssets.animalShark, 'TIBURON'),
    _WordEntry(AppAssets.animalCrab, 'CANGREJO'),
    _WordEntry(AppAssets.animalLobster, 'LANGOSTA'),
    _WordEntry(AppAssets.animalOctopus, 'PULPO'),
    _WordEntry(AppAssets.animalOwl, 'BUHO'),
    _WordEntry(AppAssets.animalSquirrel, 'ARDILLA'),
    _WordEntry(AppAssets.animalRabbit, 'CONEJO'),
    _WordEntry(AppAssets.animalBat, 'MURCIELAGO'),
    _WordEntry(AppAssets.animalBee, 'ABEJA'),
    _WordEntry(AppAssets.animalSpider, 'ARAÑA'),
    _WordEntry(AppAssets.animalAnt, 'HORMIGA'),
    _WordEntry(AppAssets.animalCricket, 'GRILLO'),
    _WordEntry(AppAssets.animalLizard, 'LAGARTIJA'),
    _WordEntry(AppAssets.animalSnake, 'SERPIENTE'),
    _WordEntry(AppAssets.animalUnicorn, 'UNICORNIO'),
    _WordEntry(AppAssets.animalDragon, 'DRAGON'),
    _WordEntry(AppAssets.objBicycle, 'BICICLETA'),
    _WordEntry(AppAssets.objVan, 'FURGONETA'),
    _WordEntry(AppAssets.objHelicopter, 'HELICOPTERO'),
    _WordEntry(AppAssets.objRocket, 'COHETE'),
    _WordEntry(AppAssets.objCruiser, 'CRUCERO'),
    _WordEntry(AppAssets.objAirplane, 'AVION'),
    _WordEntry(AppAssets.objTaxi, 'TAXI'),
    _WordEntry(AppAssets.objFireTruck, 'BOMBEROS'),
    _WordEntry(AppAssets.objAmbulance, 'AMBULANCIA'),
    _WordEntry(AppAssets.objTruck, 'CAMION'),
    _WordEntry(AppAssets.objTractor, 'TRACTOR'),
    _WordEntry(AppAssets.objScooter, 'PATINETE'),
    _WordEntry(AppAssets.objSkates, 'PATINES'),
    _WordEntry(AppAssets.objCanoe, 'CANOA'),
    _WordEntry(AppAssets.objTelescope, 'TELESCOPIO'),
    _WordEntry(AppAssets.objMicroscope, 'MICROSCOPIO'),
    _WordEntry(AppAssets.objTestTube, 'ADN'),
    _WordEntry(AppAssets.objTestTube, 'PROBETA'),
    _WordEntry(AppAssets.objTestTube, 'TERMOMETRO'),
    _WordEntry(AppAssets.objPaint, 'PINTURA'),
    _WordEntry(AppAssets.objPiano, 'PIANO'),
    _WordEntry(AppAssets.objViolin, 'VIOLIN'),
    _WordEntry(AppAssets.objDrum, 'TAMBOR'),
    _WordEntry(AppAssets.objSaxophone, 'SAXOFON'),
    _WordEntry(AppAssets.objDice, 'DADOS'),
    _WordEntry(AppAssets.objPuzzlePiece, 'PUZZLE'),
    _WordEntry(AppAssets.objGamepad, 'CONSOLA'),
    _WordEntry(AppAssets.foodBurger, 'HAMBURGUESA'),
    _WordEntry(AppAssets.foodPizza, 'PIZZA'),
    _WordEntry(AppAssets.foodFries, 'PATATAS'),
    _WordEntry(AppAssets.foodDonut, 'DONA'),
    _WordEntry(AppAssets.foodIceCream, 'HELADO'),
    _WordEntry(AppAssets.foodCake, 'PASTEL'),
    _WordEntry(AppAssets.foodCookie, 'GALLETA'),
    _WordEntry(AppAssets.foodChocolate, 'CHOCOLATE'),
    _WordEntry(AppAssets.foodBroccoli, 'BROCOLI'),
    _WordEntry(AppAssets.foodCorn, 'MAIZ'),
    _WordEntry(AppAssets.foodCarrot, 'ZANAHORIA'),
    _WordEntry(AppAssets.foodTomato, 'TOMATE'),
    _WordEntry(AppAssets.foodPotato, 'PATATA'),
    _WordEntry(AppAssets.foodEggplant, 'BERENJENA'),
    _WordEntry(AppAssets.foodAvocado, 'AGUACATE'),
    _WordEntry(AppAssets.foodPineapple, 'PIÑA'),
    _WordEntry(AppAssets.foodCoconut, 'COCO'),
    _WordEntry(AppAssets.foodLemon, 'LIMON'),
    _WordEntry(AppAssets.foodCherry, 'CEREZA'),
    _WordEntry(AppAssets.foodPeach, 'MELOCOTON'),
    _WordEntry(AppAssets.foodPear, 'PERA'),
    _WordEntry(AppAssets.foodKiwi, 'KIWI'),
    _WordEntry(AppAssets.foodWatermelon, 'SANDIA'),
    _WordEntry(AppAssets.natureMushroom, 'HONGO'),
  ];
  // Note: fixed 'Elephant' to '🐘' in my mind but wait, I typed 'Elephant' in the chunk. I should fix it.

  // ── Level config ──────────────────────────────────────────────────────────
  int get _minWordLength {
    if (widget.level == 1) return 3;
    if (widget.level == 2) return 3;
    if (widget.level == 3) return 4;
    if (widget.level == 4) return 4;
    if (widget.level == 5) return 5;
    if (widget.level == 6) return 5;
    if (widget.level == 7) return 6;
    if (widget.level == 8) return 6;
    if (widget.level == 9) return 7;
    return 7;
  }

  int get _maxWordLength {
    if (widget.level == 1) return 3;
    if (widget.level == 2) return 4;
    if (widget.level == 3) return 4;
    if (widget.level == 4) return 5;
    if (widget.level == 5) return 5;
    if (widget.level == 6) return 6;
    if (widget.level == 7) return 6;
    if (widget.level == 8) return 7;
    if (widget.level == 9) return 10;
    return 20;
  }

  bool get _hasTimer => widget.level >= 6;

  int get _timerLimit {
    if (widget.level <= 7) return 30;
    if (widget.level <= 9) return 25;
    return 20;
  }

  static const int _totalQuestions = 8;

  // ── Game state ────────────────────────────────────────────────────────────
  late _WordEntry _currentEntry;
  late List<String> _scrambledLetters; // shuffled source tiles
  List<String?> _answerSlots = []; // filled answer area (same length as word)
  List<bool> _tileUsed = []; // which source tile has been placed

  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  int _questionsAnswered = 0;
  bool _submitted = false;
  bool _celebrating = false;
  bool _isPaused = false;
  int _consecutiveErrors = 0;
  int? _tipSlotIndex;
  Timer? _tipTimer;
  bool _hourglassActive = false;
  Timer? _hourglassTimer;

  Timer? _timer;
  int _timeLeft = 0;

  late AnimationController _multiplierController;

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _generateQuestion();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['word_order'] ?? false;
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
          title: '¡Ordena la Palabra!',
          description: 'Mira la imagen y las letras que están desordenadas.',
          visual: Icon(Icons.sort_by_alpha, size: 80, color: Colors.indigo),
        ),
        const InstructionStep(
          title: 'Toca las Letras',
          description: 'Toca cada letra en el orden correcto para formar la palabra.',
          visual: Icon(Icons.touch_app, size: 80, color: Colors.green),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'word_order');
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _multiplierController.dispose();
    _tipTimer?.cancel();
    _hourglassTimer?.cancel();
    super.dispose();
  }

  void _generateQuestion() {
    final eligible = _pool
        .where((e) =>
            e.word.length >= _minWordLength && e.word.length <= _maxWordLength)
        .toList();
    if (eligible.isEmpty) {
      _currentEntry = _pool.last;
    } else {
      _currentEntry = eligible[_rng.nextInt(eligible.length)];
    }

    _scrambledLetters = _currentEntry.word.split('')..shuffle(_rng);
    // Ensure actually scrambled (not identical)
    int attempts = 0;
    while (_scrambledLetters.join() == _currentEntry.word && attempts < 20) {
      _scrambledLetters.shuffle(_rng);
      attempts++;
    }

    _answerSlots = List.filled(_currentEntry.word.length, null);
    _tileUsed = List.filled(_currentEntry.word.length, false);
    _submitted = false;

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
      if (_isPaused || _hourglassActive) return;

      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        t.cancel();
        _onTimeUp();
      }
    });
  }

  void _onTimeUp() {
    if (_submitted) return;
    setState(() {
      _submitted = true;
      _multiplier = 1;
      if (_lives > 0) _lives--;
    });
    if (_lives == 0) {
      Future.delayed(const Duration(milliseconds: 1400), _handleGameOver);
    } else {
      Future.delayed(const Duration(milliseconds: 1400), _nextQuestion);
    }
  }

  bool get _answerComplete => _answerSlots.every((s) => s != null);

  void _onTileTap(int tileIndex) {
    if (_submitted || _tileUsed[tileIndex] || _isPaused) return;
    // Place in first empty slot
    final slot = _answerSlots.indexWhere((s) => s == null);
    if (slot == -1) return;
    setState(() {
      _answerSlots[slot] = _scrambledLetters[tileIndex];
      _tileUsed[tileIndex] = true;
    });
    if (_answerComplete) {
      _timer?.cancel();
      _evaluate();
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
      _consecutiveErrors++;
      if (_lives > 0) _lives--;
      ref.read(gameStreakProvider.notifier).resetStreak();
    });
    if (_lives == 0) {
      _timer?.cancel();
      _handleGameOver();
    }
  }

  void _onAnswerTap(int slotIndex) {
    if (_submitted || _answerSlots[slotIndex] == null || _isPaused) return;
    // Find which source tile this came from (oldest unmatched)
    final letter = _answerSlots[slotIndex]!;
    // Find the first used tile with that letter to mark as unused
    for (int i = 0; i < _scrambledLetters.length; i++) {
      if (_tileUsed[i] && _scrambledLetters[i] == letter) {
        setState(() {
          _tileUsed[i] = false;
          _answerSlots[slotIndex] = null;
        });
        return;
      }
    }
  }

  void _evaluate() {
    final word = _currentEntry.word;
    final answer = _answerSlots.join();
    final isCorrect = answer == word;
    setState(() {
      _submitted = true;
      if (isCorrect) {
        SoundManager.playSuccess();
        ref.read(gameStreakProvider.notifier).addHit(context);
        _consecutiveErrors = 0;
        _sessionScore += 20 * _multiplier;
        if (_multiplier < 5) _multiplier++;
      } else {
        _multiplier = 1;
        _triggerError();
      }
    });

    if (isCorrect) {
      Future.delayed(const Duration(milliseconds: 1400), _nextQuestion);
    } else if (_lives == 0) {
      Future.delayed(const Duration(milliseconds: 1400), _handleGameOver);
    } else {
      // No-advance: reset slots for retry
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) {
          setState(() {
            _answerSlots = List.filled(_currentEntry.word.length, null);
            _tileUsed = List.filled(_currentEntry.word.length, false);
            _submitted = false;
            if (_hasTimer) _startTimer();
          });
        }
      });
    }
  }

  void _nextQuestion() {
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
    _timer?.cancel();
    _addPointsToProfile();
    GameNotification.showGameOver(
      context: context,
      level: widget.level,
      score: _sessionScore,
      onRestartLevel: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => WordOrderGameScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const WordOrderGameScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onLevelComplete() {
    _timer?.cancel();
    setState(() => _celebrating = true);
    _addPointsToProfile();

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'word_order', widget.level + 1);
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
                  builder: (_) =>
                      WordOrderGameScreen(level: widget.level + 1))),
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
                      builder: (_) =>
                          WordOrderGameScreen(level: widget.level)));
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
                          WordOrderGameScreen(level: widget.level + 1)));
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
    final word = _currentEntry.word;

    // Result check
    final bool? resultCorrect =
        _submitted ? (_answerSlots.join() == word) : null;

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
          backgroundColor: Colors.indigo.shade50,
          appBar: AppBar(
            title: Text(isMultiplayer
                ? 'Ordena las Palabras – ${currentProfile?.name ?? ''}'
                : 'Ordena las Palabras – Nivel ${widget.level}'),
            backgroundColor: isMultiplayer
                ? Colors.deepPurpleAccent
                : Colors.indigo.shade500,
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
                  onPressed: _showOrderTip,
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
                    const SizedBox(height: 8),
                    Text(
                        'Pregunta ${_questionsAnswered + 1} de $_totalQuestions',
                        style: const TextStyle(
                            fontSize: 14, color: Colors.black54)),
                    const SizedBox(height: 10),
                    // Emoji replaced with SVG
                    SvgPicture.asset(_currentEntry.assetPath, height: 100),
                    const SizedBox(height: 8),
                    const Text('Ordena las letras para formar la palabra',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text(
                        'Toca una letra para colocarla • Toca la respuesta para quitarla',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: Colors.black45)),
                    const SizedBox(height: 14),

                    // ── Answer Slots ──────────────────────────────────────────────
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(word.length, (i) {
                          final filled = _answerSlots[i];
                          Color boxColor;
                          if (filled == null) {
                            boxColor = Colors.white;
                          } else if (_submitted) {
                            boxColor = (resultCorrect != null && resultCorrect)
                                ? Colors.green.shade300
                                : Colors.red.shade300;
                          } else if (_tipSlotIndex == i) {
                            boxColor = Colors.yellow.shade200;
                          } else {
                            boxColor = Colors.indigo.shade100;
                          }

                          final isTip = _tipSlotIndex == i;

                          return GestureDetector(
                            onTap: () => _onAnswerTap(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 38,
                              height: 48,
                              decoration: BoxDecoration(
                                color: boxColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isTip
                                      ? Colors.orange
                                      : (filled != null ? Colors.indigo : Colors.grey.shade400),
                                  width: (filled != null || isTip) ? 3 : 1.5,
                                ),
                                boxShadow: filled != null
                                    ? [
                                        BoxShadow(
                                            color: Colors.indigo.withAlpha(60),
                                            blurRadius: 4)
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: Text(filled ?? '',
                                    style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.indigo)),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    // Result feedback
                    if (_submitted) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            (resultCorrect != null && resultCorrect)
                                ? AppAssets.uiFeedbackCorrect
                                : AppAssets.uiFeedbackError,
                            width: 24,
                            height: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            (resultCorrect != null && resultCorrect)
                                ? '¡Correcto!'
                                : '¡Incorrecto! Era: ${_currentEntry.word}',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: (resultCorrect != null && resultCorrect)
                                    ? Colors.green
                                    : Colors.red),
                          ),
                        ],
                      ),
                    ],

                    const Spacer(),

                    // ── Source Tiles ──────────────────────────────────────────────
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 6)
                        ],
                      ),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: List.generate(_scrambledLetters.length, (i) {
                          final used = _tileUsed[i];
                          return GestureDetector(
                            onTap: () => _onTileTap(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: used
                                    ? Colors.grey.shade200
                                    : Colors.indigo.shade400,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: used
                                    ? null
                                    : [
                                        const BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 4,
                                            offset: Offset(0, 2))
                                      ],
                              ),
                              child: Center(
                                child: Text(
                                  used ? '' : _scrambledLetters[i],
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              PauseOverlay(
                isPaused: _isPaused,
                onResume: () => setState(() => _isPaused = false),
                onMenu: () => Navigator.pop(context),
              ),
              if (_errorCount > 0)
                FailureFlash(key: ValueKey('wordorder_fail_$_errorCount')),
              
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

    _showOrderTip();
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
  void _showOrderTip() {
    if (_isPaused || _celebrating || _submitted) return;

    // Find first empty slot
    int firstEmpty = _answerSlots.indexOf(null);
    if (firstEmpty == -1) return;

    // Correct character for this slot
    String correctChar = _currentEntry.word[firstEmpty];

    setState(() {
      _tipSlotIndex = firstEmpty;
    });

    GameNotification.showTip(
      context: context,
      tip: "¡Mira! La letra que sigue es la '$correctChar'."
    );

    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted) setState(() => _tipSlotIndex = null);
    });
  }
}
