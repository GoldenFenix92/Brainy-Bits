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
import '../../utils/responsive_utils.dart';
import '../../widgets/game_instructions_dialog.dart';

class FindDifferencesScreen extends ConsumerStatefulWidget {
  final int level;
  const FindDifferencesScreen({super.key, required this.level});

  @override
  ConsumerState<FindDifferencesScreen> createState() => _FindDifferencesScreenState();
}

class _DifferenceItem {
  final double x; // 0.0 to 1.0
  final double y; // 0.0 to 1.0
  final String asset1;
  final String asset2;
  final bool isDifference;
  bool found = false;

  _DifferenceItem({
    required this.x,
    required this.y,
    required this.asset1,
    required this.asset2,
    required this.isDifference,
  });
}

class _ThemeData {
  final String backgroundAsset;
  final List<String> staticAssets;
  final List<List<String>> differencePairs;

  _ThemeData({
    required this.backgroundAsset,
    required this.staticAssets,
    required this.differencePairs,
  });
}

final List<_ThemeData> _allThemes = [
  _ThemeData(
    backgroundAsset: 'assets/images/find_differences_bg_farm.png',
    staticAssets: [
      AppAssets.natureTree, AppAssets.natureCloud, AppAssets.natureFlowerSunflower,
      AppAssets.natureWoodLog, AppAssets.natureHouse, AppAssets.objTractor,
      AppAssets.animalSheep, AppAssets.animalCow, AppAssets.animalChicken
    ],
    differencePairs: [
      [AppAssets.foodApple, AppAssets.foodPear],
      [AppAssets.animalButterfly, AppAssets.animalBee],
      [AppAssets.animalCat, AppAssets.animalDog],
      [AppAssets.natureSun, AppAssets.natureMoon],
      [AppAssets.uiBalloon, AppAssets.objGift],
      [AppAssets.objFireTruck, AppAssets.objBicycle],
      [AppAssets.uiScoreStar, AppAssets.uiSparkles],
      [AppAssets.foodBroccoli, AppAssets.foodCarrot],
      [AppAssets.animalDuck, AppAssets.animalSwan],
      [AppAssets.foodStrawberry, AppAssets.foodCherry],
      [AppAssets.animalOwl, AppAssets.animalBat],
      [AppAssets.natureRainbow, AppAssets.natureCloud]
    ],
  ),
  _ThemeData(
    backgroundAsset: 'assets/images/find_differences_bg_ocean.png',
    staticAssets: [
      AppAssets.natureShell, AppAssets.natureBubbles, AppAssets.objSailboat,
      AppAssets.objIceCube, AppAssets.objBeachUmbrella, AppAssets.natureIsland
    ],
    differencePairs: [
      [AppAssets.animalFish, AppAssets.animalBlowfish],
      [AppAssets.animalDolphin, AppAssets.animalWhale],
      [AppAssets.animalOctopus, AppAssets.animalSquid],
      [AppAssets.animalShark, AppAssets.animalWhale],
      [AppAssets.animalCrab, AppAssets.animalShrimp],
      [AppAssets.natureShell, AppAssets.animalSnail],
      [AppAssets.natureOceanWave, AppAssets.natureBubbles],
      [AppAssets.objCruiser, AppAssets.objSailboat],
      [AppAssets.objSurf, AppAssets.objBeachUmbrella]
    ],
  ),
  _ThemeData(
    backgroundAsset: 'assets/images/find_differences_bg_space.png',
    staticAssets: [
      AppAssets.uiGlowStar, AppAssets.uiSparkles, AppAssets.naturePlanetSaturn,
      AppAssets.natureMilkyWay, AppAssets.objUfoSpaceship
    ],
    differencePairs: [
      [AppAssets.objRocket, AppAssets.objUfoSpaceship],
      [AppAssets.naturePlanetEarth, AppAssets.natureMoon],
      [AppAssets.natureSun, AppAssets.natureMoon],
      [AppAssets.objSatelliteDish, AppAssets.objRocket],
      [AppAssets.objAstronaut, AppAssets.objAlien],
      [AppAssets.objTelescope, AppAssets.objMicroscope],
      [AppAssets.natureSun, AppAssets.objRocket],
      [AppAssets.natureMoon, AppAssets.naturePlanetSaturn]
    ],
  ),
  _ThemeData(
    backgroundAsset: 'assets/images/find_differences_bg_jungle.png',
    staticAssets: [
      AppAssets.natureTree, AppAssets.natureLeafGreen, AppAssets.natureFlowerRose,
      AppAssets.animalCaterpillar, AppAssets.animalSnail
    ],
    differencePairs: [
      [AppAssets.animalMonkey, AppAssets.animalGorilla],
      [AppAssets.animalSnake, AppAssets.animalLizard],
      [AppAssets.animalParrot, AppAssets.animalEagle],
      [AppAssets.animalTiger, AppAssets.animalLion],
      [AppAssets.animalElephant, AppAssets.animalRhino],
      [AppAssets.animalGiraffe, AppAssets.animalZebra],
      [AppAssets.animalCrocodile, AppAssets.animalLizard],
      [AppAssets.natureFlowerRose, AppAssets.natureFlowerSunflower]
    ],
  ),
  _ThemeData(
    backgroundAsset: 'assets/images/find_differences_bg_city.png',
    staticAssets: [
      AppAssets.natureHouse, AppAssets.natureHouse, AppAssets.natureHut,
      AppAssets.natureNightCity, AppAssets.objFerrisWheel, AppAssets.objCastle
    ],
    differencePairs: [
      [AppAssets.objFireTruck, AppAssets.objAmbulance],
      [AppAssets.objTrain, AppAssets.objBicycle],
      [AppAssets.objSkateboard, AppAssets.objBicycle],
      [AppAssets.animalDog, AppAssets.animalCat],
      [AppAssets.animalRabbit, AppAssets.animalHamster],
      [AppAssets.natureTree, AppAssets.naturePineTree],
      [AppAssets.natureHouse, AppAssets.natureHut]
    ],
  ),
];

class _FindDifferencesScreenState extends ConsumerState<FindDifferencesScreen> with TickerProviderStateMixin {
  final Random _rng = Random();
  int _sessionScore = 0;
  bool _celebrating = false;
  
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  int _consecutiveErrors = 0;
  int? _tipDifferenceIndex;
  Timer? _tipTimer;
  bool _isPaused = false;
  late AnimationController _multiplierController;
  
  late int _totalDifferences;
  late List<_DifferenceItem> _items;
  int _foundCount = 0;
  late _ThemeData _currentTheme;

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
    _setupLevel();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['find_differences'] ?? false;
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
          title: 'Observa Atentamente',
          description: 'Revisa cuidadosamente ambas imágenes. ¡Parecen idénticas pero tienen secretos!',
          visual: Icon(Icons.visibility, size: 80, color: Colors.blueAccent),
        ),
        const InstructionStep(
          title: 'Atrapa las Diferencias',
          description: 'Cuando encuentres un objeto diferente, tócalo rápidamente. Usa todo el tiempo que necesites.',
          visual: Icon(Icons.touch_app, size: 80, color: Colors.orangeAccent),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'find_differences');
        }
      }
    });
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _multiplierController.dispose();
    super.dispose();
  }

  void _setupLevel() {
    _currentTheme = _allThemes[_rng.nextInt(_allThemes.length)];
    _totalDifferences = 3 + (widget.level - 1) * 3 ~/ 9;
    if (_totalDifferences > 6) _totalDifferences = 6;
    _generateItems();
    _foundCount = 0;
  }

  void _generateItems() {
    _items = [];
    for (int i = 0; i < 8; i++) {
      String asset = _currentTheme.staticAssets[_rng.nextInt(_currentTheme.staticAssets.length)];
      _items.add(_DifferenceItem(
        x: 0.1 + _rng.nextDouble() * 0.8,
        y: 0.1 + _rng.nextDouble() * 0.8,
        asset1: asset,
        asset2: asset,
        isDifference: false,
      ));
    }
    final pairs = List<List<String>>.from(_currentTheme.differencePairs);
    pairs.shuffle(_rng);
    for (int i = 0; i < _totalDifferences; i++) {
      final pair = pairs[i % pairs.length];
      _items.add(_DifferenceItem(
        x: 0.1 + _rng.nextDouble() * 0.8,
        y: 0.1 + _rng.nextDouble() * 0.8,
        asset1: pair[0],
        asset2: pair[1],
        isDifference: true,
      ));
    }
    _items.shuffle(_rng);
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
          context, MaterialPageRoute(builder: (_) => FindDifferencesScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const FindDifferencesScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _triggerError() {
    SoundManager.playError();
    setState(() {
      _errorCount++;
      if (_lives > 0) _lives--;
    });
    if (_lives == 0) _handleGameOver();
  }

  void _onTapPoint(double x, double y) {
    if (_celebrating || _isPaused) return;
    bool foundAny = false;
    for (var item in _items) {
      if (item.isDifference && !item.found) {
        double dx = item.x - x;
        double dy = item.y - y;
        double dist = sqrt(dx * dx + dy * dy);
        if (dist < 0.08) {
          SoundManager.playSuccess();
          setState(() {
            item.found = true;
            _foundCount++;
            _sessionScore += 20 * _multiplier;
            if (_multiplier < 5) _multiplier++;
            _consecutiveErrors = 0;
          });
          foundAny = true;
          if (_foundCount >= _totalDifferences) _onLevelComplete();
          break;
        }
      }
    }
    if (!foundAny) {
      setState(() {
        _multiplier = 1;
        _consecutiveErrors++;
      });
      _triggerError();
    }
  }

  void _onLevelComplete() {
    setState(() => _celebrating = true);
    _addPointsToProfile();
    
    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'find_differences', widget.level + 1);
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
            onNextLevel: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => FindDifferencesScreen(level: widget.level + 1))),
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
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => FindDifferencesScreen(level: widget.level)));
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
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => FindDifferencesScreen(level: widget.level + 1)));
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
          backgroundColor: Colors.orange.shade50,
          appBar: AppBar(
            title: Text(isMultiplayer ? 'Diferencias – ${currentProfile?.name ?? ''}' : 'Encuentra las Diferencias – Nivel ${widget.level}'),
            backgroundColor: Colors.orange.shade400,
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
                  onPressed: _showDifferenceTip,
                ),
              IconButton(
                icon: const Icon(Icons.pause, size: 28),
                onPressed: () {
                  if (!_celebrating && _lives > 0) setState(() => _isPaused = true);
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
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Diferencias encontradas: $_foundCount de $_totalDifferences',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(builder: (context, constraints) {
                      final bool isLandscape = constraints.maxWidth > constraints.maxHeight;
                      if (isLandscape) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          child: Row(
                            children: [
                              Expanded(child: _buildImageHalf(constraints, true, true)),
                              const VerticalDivider(width: 15, thickness: 3, color: Colors.orange),
                              Expanded(child: _buildImageHalf(constraints, false, true)),
                            ],
                          ),
                        );
                      } else {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 25.0),
                          child: Column(
                            children: [
                              Expanded(child: _buildImageHalf(constraints, true, false)),
                              const Divider(height: 15, thickness: 3, color: Colors.orange),
                              Expanded(child: _buildImageHalf(constraints, false, false)),
                            ],
                          ),
                        );
                      }
                    }),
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
              FailureFlash(key: ValueKey('fd_fail_$_errorCount')),
          ],
        ),
      ),
    ),
   );
  }

  Widget _buildImageHalf(BoxConstraints constraints, bool isOriginal, bool isLandscape) {
    return LayoutBuilder(builder: (context, box) {
      double availableWidth = box.maxWidth;
      double availableHeight = box.maxHeight;
      const double targetAspectRatioLandscape = 1.66;
      const double targetAspectRatioPortrait = 0.8;
      
      bool isMobileDevice = ResponsiveUtils.isMobile(context) || !isLandscape;
      double width, height;

      if (isLandscape) {
         height = availableHeight;
         width = height * targetAspectRatioLandscape;
         if (width > availableWidth) { 
           width = availableWidth; 
           height = width / targetAspectRatioLandscape; 
         }
      } else {
         height = availableHeight;
         width = height * targetAspectRatioPortrait;
         if (width > availableWidth) {
            width = availableWidth;
            height = width / targetAspectRatioPortrait;
         }
      }

      String bgAsset = _currentTheme.backgroundAsset;
      if (isMobileDevice) {
        bgAsset = bgAsset.replaceFirst('images/', 'images/mobile/').replaceFirst('.png', '_mobile.png');
      }

      return Center(
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(40), blurRadius: 8, offset: const Offset(0, 4))],
          ),
          clipBehavior: Clip.antiAlias,
          child: GestureDetector(
            onTapUp: (details) {
              double x = details.localPosition.dx / width;
              double y = details.localPosition.dy / height;
              _onTapPoint(x, y);
            },
            child: Stack(
              children: [
                Image.asset(bgAsset, width: width, height: height, fit: BoxFit.fill),
                ..._items.map((item) {
                  final bool isTip = _tipDifferenceIndex != null && _items.indexOf(item) == _tipDifferenceIndex;
                  return Positioned(
                    left: item.x * width - 20,
                    top: item.y * height - 20,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isTip)
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 500),
                            builder: (context, value, child) {
                              return Container(
                                width: (width * 0.15) * value,
                                height: (width * 0.15) * value,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.yellow.withValues(alpha: 0.4 * (1 - value)),
                                  border: Border.all(color: Colors.yellow, width: 2),
                                ),
                              );
                            },
                          ),
                        SvgPicture.asset(
                          isOriginal ? item.asset1 : item.asset2,
                          width: width * 0.08,
                          height: width * 0.08,
                        ),
                        if (item.found)
                          Container(
                            width: width * 0.1,
                            height: width * 0.1,
                            decoration: BoxDecoration(border: Border.all(color: Colors.green, width: 3), shape: BoxShape.circle),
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

  void _showDifferenceTip() {
    if (_tipDifferenceIndex != null) return;
    
    final unfound = _items.where((i) => i.isDifference && !i.found).toList();
    if (unfound.isEmpty) return;
    
    final target = unfound[_rng.nextInt(unfound.length)];
    setState(() {
      _tipDifferenceIndex = _items.indexOf(target);
    });

    GameNotification.showTip(
      context: context, 
      tip: '¡Mira con atención! Hay un destello sobre una de las diferencias.'
    );

    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _tipDifferenceIndex = null);
    });
  }
}
