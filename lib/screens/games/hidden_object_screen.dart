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
import '../../utils/responsive_utils.dart';
import '../../widgets/game_instructions_dialog.dart';
import '../../widgets/power_up_bar.dart';

class HiddenObjectScreen extends ConsumerStatefulWidget {
  final int level;
  const HiddenObjectScreen({super.key, required this.level});

  @override
  ConsumerState<HiddenObjectScreen> createState() => _HiddenObjectScreenState();
}

class _TargetObject {
  final String name;
  final String iconPath;
  final double x; // 0.1 to 0.9
  final double y; // 0.1 to 0.9
  bool found = false;

  _TargetObject({
    required this.name,
    required this.iconPath,
    required this.x,
    required this.y,
  });
}

class _HiddenObjectTheme {
  final String backgroundAsset;
  final List<String> distractors;
  final List<Map<String, String>> possibleTargets;

  _HiddenObjectTheme({
    required this.backgroundAsset,
    required this.distractors,
    required this.possibleTargets,
  });
}

class _HiddenObjectScreenState extends ConsumerState<HiddenObjectScreen>
    with SingleTickerProviderStateMixin {
  final Random _rng = Random();
  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  bool _isPaused = false;
  bool _celebrating = false;
  int _errorCount = 0;
  bool _hourglassActive = false;
  Timer? _hourglassTimer;
  late Timer _timer;
  int _timeLeft = 60;
  late _HiddenObjectTheme _currentTheme;
  late List<_TargetObject> _targets;
  late List<Map<String, dynamic>> _distractorPlacements;
  int _foundCount = 0;
  int _consecutiveErrors = 0;
  int? _tipObjectIndex;
  Timer? _tipTimer;
  int _totalObjects = 3;

  late AnimationController _multiplierController;

  static final List<_HiddenObjectTheme> _themes = [
    _HiddenObjectTheme(
      backgroundAsset: 'assets/images/hidden_object_playroom.png',
      distractors: [
        AppAssets.objYoYo, AppAssets.objCrayon, AppAssets.objBackpack,
        AppAssets.objSkateboard, AppAssets.objTrain, AppAssets.objSoccerBall,
        AppAssets.objPuzzlePiece, AppAssets.objGamepad, AppAssets.objDrum,
        AppAssets.objGuitar, AppAssets.objNotebook, AppAssets.objTeddyBear,
        AppAssets.objBinoculars, AppAssets.objAlarmClock, AppAssets.animalPeacock,
        AppAssets.objShapeCirclePurple, AppAssets.uiLifeHeart,
      ],
      possibleTargets: [
        {'name': 'Patito', 'icon': AppAssets.animalDuck},
        {'name': 'Pelota', 'icon': AppAssets.objBasketball},
        {'name': 'Avioncito', 'icon': AppAssets.objToyPlane},
        {'name': 'Robot', 'icon': AppAssets.objRobot},
        {'name': 'Cubo', 'icon': AppAssets.objIceCube},
      ],
    ),
    _HiddenObjectTheme(
      backgroundAsset: 'assets/images/hidden_object_egypt.png',
      distractors: [
        AppAssets.objEgyptJar, AppAssets.objScroll, AppAssets.objStatueMoai,
        AppAssets.objKaaba, AppAssets.objPickaxe, AppAssets.objCandle,
        AppAssets.natureWoodLog, AppAssets.natureHut, AppAssets.animalCamel,
        AppAssets.objStaffCane, AppAssets.animalSeahorse, AppAssets.natureCave,
        AppAssets.natureTornado, AppAssets.animalJellyfish, AppAssets.uiTextError,
      ],
      possibleTargets: [
        {'name': 'Escarabajo', 'icon': AppAssets.animalBeetle},
        {'name': 'Cofre', 'icon': AppAssets.objPictureFrame},
        {'name': 'Gato', 'icon': AppAssets.animalCatEgypt},
        {'name': 'Pirámide', 'icon': AppAssets.objShapeTriangleUp},
        {'name': 'Cetro', 'icon': AppAssets.objStaffCane},
      ],
    ),
    _HiddenObjectTheme(
      backgroundAsset: 'assets/images/hidden_object_forest.png',
      distractors: [
        AppAssets.natureLeafGreen, AppAssets.natureTree, AppAssets.natureWoodLog,
        AppAssets.animalSquirrel, AppAssets.animalOwl, AppAssets.animalLadybug,
        AppAssets.animalCricket, AppAssets.naturePineTree, AppAssets.animalButterfly,
        AppAssets.animalBee, AppAssets.objMagicHat, AppAssets.natureWaterfall,
        AppAssets.animalRaccoon, AppAssets.foodBlueberries, AppAssets.foodGarlic,
        AppAssets.uiTextCorrect,
      ],
      possibleTargets: [
        {'name': 'Hada', 'icon': AppAssets.objFairy},
        {'name': 'Conejito', 'icon': AppAssets.animalRabbit},
        {'name': 'Zorro', 'icon': AppAssets.animalFox},
        {'name': 'Bellota', 'icon': AppAssets.foodChestnut},
        {'name': 'Búho', 'icon': AppAssets.animalOwl},
      ],
    ),
    _HiddenObjectTheme(
      backgroundAsset: 'assets/images/hidden_object_space.png',
      distractors: [
        AppAssets.uiScoreStar, AppAssets.naturePlanetSaturn, AppAssets.objSatelliteDish,
        AppAssets.objRocket, AppAssets.objUfoSpaceship, AppAssets.objTelescope,
        AppAssets.objFlask, AppAssets.objBattery, AppAssets.objTools,
        AppAssets.objPager, AppAssets.natureMilkyWay, AppAssets.objCrane,
        AppAssets.uiDizzy, AppAssets.uiMegaphone, AppAssets.uiKey,
        AppAssets.uiShield,
      ],
      possibleTargets: [
        {'name': 'Robot', 'icon': AppAssets.objRobot},
        {'name': 'Marciano', 'icon': AppAssets.objAlien},
        {'name': 'Cristal', 'icon': AppAssets.objDiamond},
        {'name': 'Cohete', 'icon': AppAssets.objRocket},
        {'name': 'Cosmonauta', 'icon': AppAssets.objAstronaut},
        {'name': 'Batería', 'icon': AppAssets.objBattery},
      ],
    ),
    _HiddenObjectTheme(
      backgroundAsset: 'assets/images/hidden_object_park.png',
      distractors: [
        AppAssets.natureTree, AppAssets.naturePineTree, AppAssets.natureFlowerRose,
        AppAssets.natureFlowerSunflower, AppAssets.animalDog, AppAssets.objBicycle,
        AppAssets.objSkateboard, AppAssets.uiBalloon, AppAssets.foodIceCream,
        AppAssets.objAnchor, AppAssets.objCompass, AppAssets.objShoe,
        AppAssets.objGlasses, AppAssets.objBabyBottle, AppAssets.objMagnifyingGlass,
        AppAssets.foodCheese, AppAssets.foodSushi, AppAssets.uiIconTimer,
        AppAssets.uiHourglass,
      ],
      possibleTargets: [
        {'name': 'Cometa', 'icon': AppAssets.objKite},
        {'name': 'Pelota', 'icon': AppAssets.objSoccerBall},
        {'name': 'Helado', 'icon': AppAssets.foodIceCreamCone},
        {'name': 'Cámara', 'icon': AppAssets.objCamera},
        {'name': 'Sombrilla', 'icon': AppAssets.objBeachUmbrella},
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _setupLevel();
    _startTimer();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['hidden_object'] ?? false;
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
          title: 'Objetos Perdidos',
          description: 'Busca los objetos descritos en la caja inferior dentro del escenario.',
          visual: Icon(Icons.saved_search, size: 80, color: Colors.indigoAccent),
        ),
        const InstructionStep(
          title: 'El Tiempo Corre',
          description: '¡Tócalos cuando los descubras! Encuéntralos todos antes de que se agote el tiempo.',
          visual: Icon(Icons.timer, size: 80, color: Colors.redAccent),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'hidden_object');
        }
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _tipTimer?.cancel();
    _multiplierController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused || _hourglassActive) return;
      if (_timeLeft > 0 && !_celebrating) {
        setState(() => _timeLeft--);
      } else if (_timeLeft == 0 && !_celebrating) {
        _timer.cancel();
        _onTimeUp();
      }
    });
  }

  void _setupLevel() {
    _currentTheme = _themes[_rng.nextInt(_themes.length)];

    _totalObjects = widget.level <= 5 ? 3 : (widget.level <= 8 ? 4 : 5);
    _totalObjects = min(_totalObjects, _currentTheme.possibleTargets.length);

    var allPossible =
        List<Map<String, String>>.from(_currentTheme.possibleTargets)
          ..shuffle(_rng);
    _targets = [];
    Set<String> targetIcons = {};
    for (int i = 0; i < _totalObjects; i++) {
        _targets.add(_TargetObject(
          name: allPossible[i]['name']!,
          iconPath: allPossible[i]['icon']!,
          x: 0.15 + _rng.nextDouble() * 0.7,
          y: 0.15 + _rng.nextDouble() * 0.7,
        ));
        targetIcons.add(allPossible[i]['icon']!);
    }

    int distractorCount = 15 + (widget.level * 3);
    _distractorPlacements = [];

    List<String> validDistractors = _currentTheme.distractors
        .where((d) => !targetIcons.contains(d))
        .toList();
    if (validDistractors.isEmpty) validDistractors = _currentTheme.distractors;

    for (int i = 0; i < distractorCount; i++) {
      _distractorPlacements.add({
        'icon': validDistractors[_rng.nextInt(validDistractors.length)],
        'x': 0.1 + _rng.nextDouble() * 0.8,
        'y': 0.1 + _rng.nextDouble() * 0.8,
        'rotation': _rng.nextDouble() * 0.5 - 0.25,
        'scale': 0.8 + _rng.nextDouble() * 0.4,
      });
    }

    _timeLeft = 60;
    _sessionScore = 0;
    _multiplier = 1;
    _foundCount = 0;
    _celebrating = false;
    _errorCount = 0;
    _bonusSeconds = 0;
    _bonusTriggerKey = null;
  }

  UniqueKey? _bonusTriggerKey;
  int _bonusSeconds = 0;

  void _onTimeUp() {
    _consecutiveErrors++;
    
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
      setState(() {
        _timeLeft = 60;
      });
      _startTimer();
      return;
    }

    setState(() {
      _multiplier = 1;
      _errorCount++;
      if (_lives > 0) _lives--;
      ref.read(gameStreakProvider.notifier).resetStreak();
    });
    if (_lives == 0) {
      _handleGameOver();
    } else {
      setState(() {
        _timeLeft = 60;
      });
      _startTimer();
    }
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
          context, MaterialPageRoute(builder: (_) => HiddenObjectScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HiddenObjectScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onTapPoint(double x, double y) {
    if (_celebrating || _timeLeft == 0 || _isPaused) return;

    bool foundAny = false;
    for (var target in _targets) {
      if (target.found) continue;

      double dx = target.x - x;
      double dy = target.y - y;
      double dist = sqrt(dx * dx + dy * dy);

      if (dist < 0.07) {
        SoundManager.playSuccess();
        ref.read(gameStreakProvider.notifier).addHit(context);
        setState(() {
          target.found = true;
          _foundCount++;
          _sessionScore += (50 * _multiplier);
          _timeLeft += 3; // +3s por acierto
          _bonusSeconds = 3;
          _bonusTriggerKey = UniqueKey();
          if (_multiplier < 5) _multiplier++;
          _consecutiveErrors = 0;
        });
        foundAny = true;
        break;
      }
    }

    if (!foundAny) {
      SoundManager.playError();
      setState(() {
        _multiplier = 1;
        _consecutiveErrors++;
        _errorCount++;
        if (_lives > 0) _lives--;
        ref.read(gameStreakProvider.notifier).resetStreak();
      });
      if (_lives == 0) {
        _handleGameOver();
      }
    } else if (_foundCount >= _totalObjects) {
      _onLevelComplete();
    }
  }

  void _onLevelComplete() {
    setState(() => _celebrating = true);
    _addPointsToProfile();

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'hidden_object', widget.level + 1);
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
                      HiddenObjectScreen(level: widget.level + 1))),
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
                      builder: (_) => HiddenObjectScreen(level: widget.level)));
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
                          HiddenObjectScreen(level: widget.level + 1)));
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
          appBar: AppBar(
            title: Text(isMultiplayer
                ? 'Busca Objetos – ${currentProfile?.name ?? ''}'
                : 'Busca Objetos – Niv ${widget.level}'),
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                final shouldPop = await GameNotification.showExitConfirmation(context);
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
                  onPressed: _showHiddenObjectTip,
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
                  Expanded(child: _buildGameArea()),
                  _buildTargetHint(),
                ],
              ),
            ),
            PauseOverlay(
              isPaused: _isPaused,
              onResume: () => setState(() => _isPaused = false),
              onMenu: () => Navigator.pop(context),
            ),
            if (_errorCount > 0)
              FailureFlash(key: ValueKey('h_fail_$_errorCount')),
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

    _showHiddenObjectTip(isWand: true);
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

  Widget _buildGameArea() {
    return LayoutBuilder(builder: (context, constraints) {
      final bool isMobileDevice = ResponsiveUtils.isMobile(context) || constraints.maxWidth < 600;
      double width = constraints.maxWidth;
      double height = constraints.maxHeight;
      double aspectRatio = width / height;

      double areaWidth, areaHeight;
      if (isMobileDevice) {
        // En móvil/vertical, tratamos de aprovechar la altura disponible
        const double targetPortraitAspectRatio = 0.5625; // 9:16 aprox
        areaWidth = width;
        areaHeight = height;
        if (aspectRatio > targetPortraitAspectRatio) {
          areaWidth = areaHeight * targetPortraitAspectRatio;
        } else {
          areaHeight = areaWidth / targetPortraitAspectRatio;
        }
      } else {
        // En tablet/escritorio mantenemos apaisado
        if (aspectRatio > 1.33) {
          areaHeight = height;
          areaWidth = height * 1.33;
        } else {
          areaWidth = width;
          areaHeight = width / 1.33;
        }
      }

      String bgAsset = _currentTheme.backgroundAsset;
      if (isMobileDevice) {
        bgAsset = bgAsset.replaceFirst('images/', 'images/mobile/').replaceFirst('.png', '_mobile.png');
      }

      return Center(
        child: Container(
          width: areaWidth,
          height: areaHeight,
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withAlpha(50), blurRadius: 15)
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: GestureDetector(
            onTapUp: (details) {
              _onTapPoint(details.localPosition.dx / areaWidth,
                  details.localPosition.dy / areaHeight);
            },
            child: Stack(
              children: [
                // Background
                Image.asset(
                  bgAsset,
                  width: areaWidth,
                  height: areaHeight,
                  fit: BoxFit.cover,
                ),
                // Distractors
                ..._distractorPlacements.map((d) {
                  final size = areaWidth * 0.08 * d['scale'];
                  return Positioned(
                    left: d['x'] * areaWidth - (size / 2),
                    top: d['y'] * areaHeight - (size / 2),
                    child: Transform.rotate(
                      angle: d['rotation'],
                      child: SvgPicture.asset(
                        d['icon'],
                        width: size,
                        height: size,
                      ),
                    ),
                  );
                }),
                // Target
                ..._targets.map((t) {
                   final size = areaWidth * 0.09;
                   return Positioned(
                    left: t.x * areaWidth - (size / 2),
                    top: t.y * areaHeight - (size / 2),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (_tipObjectIndex != null && _targets.indexOf(t) == _tipObjectIndex)
                           TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 500),
                            builder: (context, value, child) {
                              return Container(
                                width: (size * 1.5) * value,
                                height: (size * 1.5) * value,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.yellow.withValues(alpha: 0.4 * (1 - value)),
                                  border: Border.all(color: Colors.yellow, width: 2),
                                ),
                              );
                            },
                          ),
                        SvgPicture.asset(
                          t.iconPath,
                          width: size,
                          height: size,
                        ),
                        if (t.iconPath == AppAssets.animalRabbit && !t.found)
                          SvgPicture.asset(
                            AppAssets.objMagicHat,
                            width: size * 1.5,
                            height: size * 1.5,
                          ),
                        if (t.found)
                          Container(
                            width: size * 1.3,
                            height: size * 1.3,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.green, width: 4),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTargetHint() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 10)
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Busca estos objetos:',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _targets
                .map((t) => Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: t.found
                                ? Colors.green.shade50
                                : Colors.blue.shade50,
                            shape: BoxShape.circle,
                            border: t.found
                                ? Border.all(color: Colors.green, width: 2)
                                : null,
                          ),
                          child: Opacity(
                            opacity: t.found ? 0.4 : 1.0,
                            child: SvgPicture.asset(
                                t.iconPath,
                                width: 24,
                                height: 24),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(t.name.split(' ').first,
                            style: TextStyle(
                              fontSize: 10,
                              color: t.found ? Colors.green : Colors.blueGrey,
                              decoration:
                                  t.found ? TextDecoration.lineThrough : null,
                            )),
                      ],
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
  void _showHiddenObjectTip({bool isWand = false}) {
    if (_tipObjectIndex != null && !isWand) return;
    
    final unfound = _targets.where((t) => !t.found).toList();
    if (unfound.isEmpty) return;
    
    final target = unfound[_rng.nextInt(unfound.length)];
    setState(() {
      _tipObjectIndex = _targets.indexOf(target);
    });

    if (!isWand) {
      GameNotification.showTip(
        context: context, 
        tip: '¡He visto algo! Busca el destello cerca de: ${target.name}.'
      );
    }

    _tipTimer?.cancel();
    _tipTimer = Timer(Duration(milliseconds: isWand ? 4000 : 2000), () {
      if (mounted) setState(() => _tipObjectIndex = null);
    });
  }
}
