import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/celebration_overlay.dart';
import '../../widgets/game_top_bar.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/animated_multiplier_badge.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/sound_manager.dart';
import '../../utils/app_assets.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../../widgets/game_instructions_dialog.dart';

class _WordEntry {
  final String assetPath;
  final String word;
  const _WordEntry(this.assetPath, this.word);
}

class WordGameScreen extends ConsumerStatefulWidget {
  final int level;
  const WordGameScreen({super.key, required this.level});

  @override
  ConsumerState<WordGameScreen> createState() => _WordGameScreenState();
}

class _WordGameScreenState extends ConsumerState<WordGameScreen>
    with TickerProviderStateMixin {
  final Random _rng = Random();

  static const List<_WordEntry> _pool = [
    _WordEntry(AppAssets.animalCat, 'GATO'),
    _WordEntry(AppAssets.animalDog, 'PERRO'),
    _WordEntry(AppAssets.foodApple, 'MANZANA'),
    _WordEntry(AppAssets.natureSun, 'SOL'),
    _WordEntry(AppAssets.natureMoon, 'LUNA'),
    _WordEntry(AppAssets.animalFrog, 'RANA'),
    _WordEntry(AppAssets.animalChicken, 'POLLO'),
    _WordEntry(AppAssets.animalCow, 'VACA'),
    _WordEntry(AppAssets.animalButterfly, 'MARIPOSA'),
    _WordEntry(AppAssets.animalFish, 'PEZ'),
    _WordEntry(AppAssets.animalElephant, 'ELEFANTE'),
    _WordEntry(AppAssets.foodGrapes, 'UVAS'),
    _WordEntry(AppAssets.objTrain, 'TREN'),
    _WordEntry(AppAssets.uiBalloon, 'GLOBO'),
    _WordEntry(AppAssets.natureRainbow, 'ARCOIRIS'),
    _WordEntry(AppAssets.natureHouse, 'CASA'),
    _WordEntry(AppAssets.uiScoreStar, 'ESTRELLA'),
    _WordEntry(AppAssets.objGuitar, 'GUITARRA'),
    _WordEntry(AppAssets.foodStrawberry, 'FRESA'),
    _WordEntry(AppAssets.animalGiraffe, 'JIRAFA'),
    _WordEntry(AppAssets.animalZebra, 'CEBRA'),
    _WordEntry(AppAssets.animalLion, 'LEON'),
    _WordEntry(AppAssets.animalBear, 'OSO'),
    _WordEntry(AppAssets.animalEagle, 'AGUILA'),
    _WordEntry(AppAssets.natureOceanWave, 'OCEANO'),
    _WordEntry(AppAssets.objTrumpet, 'TROMPETA'),
    _WordEntry(AppAssets.natureMountain, 'MONTAÑA'),
    _WordEntry(AppAssets.animalPenguin, 'PINGÜINO'),
    _WordEntry(AppAssets.animalCrocodile, 'COCODRILO'),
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
    _WordEntry(AppAssets.objTestTube, 'PROBETA'),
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
    return 8;
  }

  int get _missingCount {
    if (widget.level == 1) return 1;
    if (widget.level == 2) return 1;
    if (widget.level == 3) return 2;
    if (widget.level == 4) return 2;
    if (widget.level == 5) return 3;
    if (widget.level == 6) return 2; // with timer
    if (widget.level == 7) return 3;
    if (widget.level == 8) return 3;
    if (widget.level == 9) return 4;
    return 5;
  }

  bool get _hasTimer => widget.level >= 6;
  int get _timerLimit {
    if (widget.level <= 7) return 20;
    if (widget.level <= 9) return 15;
    return 12;
  }

  // State
  late _WordEntry _currentEntry;
  late List<int> _missingIndices; // indices in word that are missing
  late List<String?>
      _userAnswers; // what user has filled per missing slot (null = empty)
  late List<String> _letterOptions;
  int _selectedSlotIndex = 0; // The slot currently being filled

  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  int _questionsAnswered = 0;
  int _consecutiveErrors = 0;
  String? _tipLetter;
  Timer? _tipTimer;
  static const int _totalQuestions = 8;

  bool _submitted =
      false; // true after user has filled all slots and result is shown
  bool _celebrating = false;
  bool _isPaused = false;

  Timer? _timer;
  int _timeLeft = 0;
  UniqueKey? _bonusTriggerKey;
  int _bonusSeconds = 0;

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
          final hasShown = activeProfile.tutorialsShown['word_complete'] ?? false;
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
          title: '¡Completa la Palabra!',
          description: 'Adivina qué letras faltan para completar el nombre de la imagen.',
          visual: Icon(Icons.spellcheck, size: 80, color: Colors.blueAccent),
        ),
        const InstructionStep(
          title: 'Elige la Letra Correcta',
          description: 'Revisa las opciones abajo y toca la letra que falta.',
          visual: Icon(Icons.touch_app, size: 80, color: Colors.green),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'word_complete');
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tipTimer?.cancel();
    _multiplierController.dispose();
    super.dispose();
  }

  void _generateQuestion({bool isNext = false}) {
    final eligible =
        _pool.where((e) => e.word.length >= _minWordLength).toList();
    _currentEntry = eligible[_rng.nextInt(eligible.length)];
    final word = _currentEntry.word;

    List<int> indices = List.generate(word.length, (i) => i)..shuffle(_rng);
    _missingIndices = indices.take(_missingCount).toList();
    _userAnswers = List.filled(_missingCount, null);
    _selectedSlotIndex = 0;
    _submitted = false;
    _buildLetterOptions();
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
      if (_isPaused) {
        return;
      }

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
    if (_submitted) return;
    _consecutiveErrors++;
    setState(() {
      _multiplier = 1;
      _errorCount++;
      if (_lives > 0) _lives--;
    });
    if (_lives == 0) {
      Future.delayed(const Duration(milliseconds: 1200), _handleGameOver);
    } else {
      // Stay on same question
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) {
          setState(() {
            _userAnswers = List.filled(_missingCount, null);
            _selectedSlotIndex = 0;
            _submitted = false;
            if (_hasTimer) _startTimer();
          });
        }
      });
    }
  }

  void _buildLetterOptions() {
    final word = _currentEntry.word;
    final correctLetters = _missingIndices.map((i) => word[i]).toSet();
    const alphabet = 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ';
    final Set<String> opts = {...correctLetters};
    while (opts.length < 8) {
      opts.add(alphabet[_rng.nextInt(alphabet.length)]);
    }
    _letterOptions = opts.toList()..shuffle(_rng);
  }

  int? get _firstEmptySlot {
    for (int i = 0; i < _userAnswers.length; i++) {
      if (_userAnswers[i] == null) return i;
    }
    return null;
  }

  bool get _allSlotsFilled => _userAnswers.every((a) => a != null);

  void _onLetterTap(String letter) {
    if (_submitted || _isPaused) return;

    setState(() {
      _userAnswers[_selectedSlotIndex] = letter;

      // Move to next empty slot automatically
      int? nextEmpty = _firstEmptySlot;
      if (nextEmpty != null) {
        _selectedSlotIndex = nextEmpty;
      }
    });

    // If all slots filled, evaluate
    if (_allSlotsFilled) {
      _timer?.cancel();
      _evaluate();
    }
  }

  void _triggerError() {
    SoundManager.playError();
    setState(() {
      _errorCount++;
      if (_lives > 0) _lives--;
    });
    if (_lives == 0) {
      _timer?.cancel();
      _handleGameOver();
    }
  }

  void _onClearLast() {
    if (_submitted || _isPaused) {
      return;
    }

    setState(() {
      // Clear current slot if not null, otherwise clear previous
      if (_userAnswers[_selectedSlotIndex] != null) {
        _userAnswers[_selectedSlotIndex] = null;
      } else {
        // Find previous non-null or just previous slot
        int prev = _selectedSlotIndex - 1;
        if (prev >= 0) {
          _userAnswers[prev] = null;
          _selectedSlotIndex = prev;
        }
      }
    });
  }

  void _evaluate() {
    final word = _currentEntry.word;
    bool allCorrect = true;
    for (int i = 0; i < _missingIndices.length; i++) {
      if (_userAnswers[i] != word[_missingIndices[i]]) {
        allCorrect = false;
        break;
      }
    }

    setState(() {
      _submitted = true;
      if (allCorrect) {
        SoundManager.playSuccess();
        _sessionScore += 15 * _multiplier;
        if (_multiplier < 5) _multiplier++;
        _consecutiveErrors = 0;
        if (_hasTimer) {
          _timeLeft += 3; // Aumento de 3 segundos por acierto
          _bonusSeconds = 3;
          _bonusTriggerKey = UniqueKey();
        }
      } else {
        _multiplier = 1;
        _consecutiveErrors++;
        _triggerError();
      }
    });

    if (allCorrect) {
      Future.delayed(const Duration(milliseconds: 1200), _nextQuestion);
    } else if (_lives == 0) {
      Future.delayed(const Duration(milliseconds: 1200), _handleGameOver);
    } else {
      // Reset for retry
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _userAnswers = List.filled(_missingCount, null);
            _selectedSlotIndex = 0;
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
        _generateQuestion(isNext: true);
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
          context,
          MaterialPageRoute(
              builder: (_) => WordGameScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => const WordGameScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onLevelComplete() {
    _timer?.cancel();
    setState(() => _celebrating = true);
    _addPointsToProfile();

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'word_complete', widget.level + 1);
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
                  builder: (_) => WordGameScreen(level: widget.level + 1))),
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
                      builder: (_) => WordGameScreen(level: widget.level)));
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
                      builder: (_) => WordGameScreen(level: widget.level + 1)));
            },
          );
        }
      }
    });
  }

  Widget _buildWordDisplay() {
    final word = _currentEntry.word;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(word.length, (i) {
            final missingSlot = _missingIndices.indexOf(i);
            final isMissing = missingSlot != -1;
            String display;
            Color boxColor;
            Color textColor;

            if (!isMissing) {
              display = word[i];
              boxColor = Colors.grey.shade100;
              textColor = Colors.blueGrey;
            } else {
              final filled = _userAnswers[missingSlot];
              if (filled == null) {
                display = '?';
                boxColor = Colors.white;
                textColor = Colors.grey.shade400;
              } else if (_submitted) {
                final isCorrect = filled == word[i];
                display = filled;
                boxColor =
                    isCorrect ? Colors.green.shade200 : Colors.red.shade200;
                textColor =
                    isCorrect ? Colors.green.shade900 : Colors.red.shade900;
              } else {
                display = filled;
                boxColor = Colors.blue.shade100;
                textColor = Colors.blue.shade900;
              }
            }

            return GestureDetector(
              onTap: !isMissing || _submitted
                  ? null
                  : () {
                      setState(() {
                        _selectedSlotIndex = missingSlot;
                      });
                    },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 44,
                height: 54,
                decoration: BoxDecoration(
                  color: isMissing && missingSlot == _selectedSlotIndex
                      ? Colors.orange.shade50
                      : boxColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isMissing
                        ? (missingSlot == _selectedSlotIndex
                            ? Colors.orange.shade400
                            : (boxColor != Colors.white
                                ? Colors.blue.shade300
                                : Colors.grey.shade400))
                        : Colors.grey.shade300,
                    width: isMissing && missingSlot == _selectedSlotIndex ? 3 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 4,
                        offset: const Offset(0, 2)),
                  ],
                ),
                child: Center(
                  child: Text(
                    display,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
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
          backgroundColor: Colors.green.shade50,
          appBar: AppBar(
            title: Text(isMultiplayer
                ? 'Completa – ${currentProfile?.name ?? ''}'
                : 'Completa – Niv ${widget.level}'),
            backgroundColor: Colors.green.shade600,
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
                  onPressed: _showWordTip,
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
                      hasTimer: _hasTimer && !_submitted,
                      currentLevel: widget.level,
                    ),
                    const SizedBox(height: 8),
                    Text(
                        'Pregunta ${_questionsAnswered + 1} de $_totalQuestions',
                        style: const TextStyle(
                            fontSize: 14, color: Colors.black54)),
                    const Spacer(),
                    SvgPicture.asset(_currentEntry.assetPath, height: 120),
                    const SizedBox(height: 14),
                    const Text('¿Cuáles letras faltan?',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    if (_missingCount > 1)
                      const Text('Selecciona las letras en cualquier orden',
                          style:
                              TextStyle(fontSize: 14, color: Colors.blueGrey)),
                    const SizedBox(height: 24),
                    _buildWordDisplay(),
                    if (_submitted) ...[
                      const SizedBox(height: 20),
                      Builder(
                        builder: (context) {
                          final isCorrect = _userAnswers.indexed.every((e) =>
                              _currentEntry.word[_missingIndices[e.$1]] ==
                              e.$2);
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                isCorrect
                                    ? AppAssets.uiFeedbackCorrect
                                    : AppAssets.uiFeedbackError,
                                width: 28,
                                height: 28,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isCorrect ? '¡Correcto!' : '¡Incorrecto!',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: isCorrect ? Colors.green : Colors.red,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                    const Spacer(),
                    // Letter grid
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: _letterOptions
                            .map((letter) => SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _tipLetter == letter ? Colors.yellow.shade100 : Colors.white,
                                      foregroundColor: Colors.black,
                                      elevation: 5,
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(15),
                                          side: _tipLetter == letter 
                                              ? const BorderSide(color: Colors.orange, width: 3)
                                              : BorderSide.none),
                                    ),
                                    onPressed: _submitted
                                        ? null
                                        : () => _onLetterTap(letter),
                                    child: Text(letter,
                                        style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!_submitted && _userAnswers.any((a) => a != null))
                      TextButton.icon(
                        onPressed: _onClearLast,
                        icon: const Icon(Icons.backspace_outlined, size: 18),
                        label: const Text('Borrar última'),
                        style: TextButton.styleFrom(
                            foregroundColor: Colors.red.shade400,
                            textStyle:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              PauseOverlay(
                isPaused: _isPaused,
                onResume: () => setState(() => _isPaused = false),
                onMenu: () => Navigator.pop(context),
              ),
              if (_errorCount > 0)
                FailureFlash(key: ValueKey('word_fail_$_errorCount')),
            ],
          ),
        ),
      ),
    );
  }
  void _showWordTip() {
    if (_submitted || _tipLetter != null) return;
    
    // Find correct letter for current selected slot
    final word = _currentEntry.word;
    final correctChar = word[_missingIndices[_selectedSlotIndex]];
    
    setState(() {
      _tipLetter = correctChar;
    });

    GameNotification.showTip(
      context: context, 
      tip: '¡Esa letra parece que encaja bien! Busca la que brilla.'
    );

    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _tipLetter = null);
    });
  }
}
