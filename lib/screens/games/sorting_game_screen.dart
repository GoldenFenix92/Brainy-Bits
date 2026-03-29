import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/celebration_overlay.dart';
import '../../widgets/game_top_bar.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../../widgets/animated_multiplier_badge.dart';
import '../../utils/sound_manager.dart';
import '../../utils/app_assets.dart';
import '../../widgets/game_instructions_dialog.dart';

enum _SortCategory {
  red,
  blue,
  yellow,
  green,
  orange,
  pink,
  circle,
  square,
  triangle,
  star,
  domestic,
  wild,
  fruit,
  vegetable,
  space,
  ocean
}

class _SortItem {
  final String assetPath;
  final _SortCategory category;
  final Color? filterColor;
  _SortItem(this.assetPath, this.category, {this.filterColor});
}

class SortingGameScreen extends ConsumerStatefulWidget {
  final int level;
  const SortingGameScreen({super.key, required this.level});

  @override
  ConsumerState<SortingGameScreen> createState() => _SortingGameScreenState();
}

class _SortingGameScreenState extends ConsumerState<SortingGameScreen>
    with TickerProviderStateMixin {
  final Random _rng = Random();

  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  int _roundsCompleted = 0;
  static const int _totalRounds = 6;
  bool _celebrating = false;
  bool _isPaused = false;
  int _consecutiveErrors = 0;
  _SortCategory? _tipCategory;
  Timer? _tipTimer;

  late List<_SortItem> _itemsToSort;
  late List<_SortCategory> _targetCategories;
  late Map<_SortCategory, List<_SortItem>> _buckets;

  late AnimationController _multiplierController;

  // ── Item pools ─────────────────────────────────────────────────────────────
  final _colorItems = [
    // Red
    _SortItem(AppAssets.foodApple, _SortCategory.red),
    _SortItem(AppAssets.natureFlowerRose, _SortCategory.red),
    _SortItem(AppAssets.foodStrawberry, _SortCategory.red),
    _SortItem(AppAssets.objShapeCircleRed, _SortCategory.red),
    // Blue
    _SortItem(AppAssets.animalWhale, _SortCategory.blue),
    _SortItem(AppAssets.uiHeartBlue, _SortCategory.blue),
    _SortItem(AppAssets.objIceCube, _SortCategory.blue, filterColor: Colors.blue.shade300),
    _SortItem(AppAssets.objShapeCircleBlue, _SortCategory.blue),
    // Yellow
    _SortItem(AppAssets.foodLemon, _SortCategory.yellow),
    _SortItem(AppAssets.uiScoreStar, _SortCategory.yellow),
    _SortItem(AppAssets.natureFlowerSunflower, _SortCategory.yellow),
    _SortItem(AppAssets.objShapeCircleYellow, _SortCategory.yellow),
    // Green
    _SortItem(AppAssets.natureLeafGreen, _SortCategory.green),
    _SortItem(AppAssets.animalTurtle, _SortCategory.green),
    _SortItem(AppAssets.foodBroccoli, _SortCategory.green),
    _SortItem(AppAssets.objShapeCircleGreen, _SortCategory.green),
    // Orange
    _SortItem(AppAssets.foodOrange, _SortCategory.orange),
    _SortItem(AppAssets.foodCarrot, _SortCategory.orange),
    _SortItem(AppAssets.foodPumpkin, _SortCategory.orange, filterColor: Colors.orange.shade500),
    _SortItem(AppAssets.objShapeCircleOrange, _SortCategory.orange),
    // Pink
    _SortItem(AppAssets.natureFlowerCherry, _SortCategory.pink),
    _SortItem(AppAssets.uiHeartPink, _SortCategory.pink),
    _SortItem(AppAssets.uiRibbonBow, _SortCategory.pink, filterColor: Colors.pinkAccent),
    _SortItem(AppAssets.natureFlowerTulip, _SortCategory.pink, filterColor: Colors.pink.shade300),
  ];

  final _shapeItems = [
    _SortItem(AppAssets.objShapeRingRed, _SortCategory.circle),
    _SortItem(AppAssets.objShapeCircleBlue, _SortCategory.circle),
    _SortItem(AppAssets.objShapeCircleOrange, _SortCategory.circle),
    _SortItem(AppAssets.objSoccerBall, _SortCategory.circle),
    _SortItem(AppAssets.objShapeSquareBlack, _SortCategory.square),
    _SortItem(AppAssets.objShapeSquareBlue, _SortCategory.square),
    _SortItem(AppAssets.objShapeSquareSmall, _SortCategory.square),
    _SortItem(AppAssets.objPictureFrame, _SortCategory.square),
    _SortItem(AppAssets.objShapeTriangleUp, _SortCategory.triangle),
    _SortItem(AppAssets.objShapeTriangleDown, _SortCategory.triangle),
    _SortItem(AppAssets.objRulerTriangle, _SortCategory.triangle),
    _SortItem(AppAssets.objShapeWarning, _SortCategory.triangle),
    _SortItem(AppAssets.uiScoreStar, _SortCategory.star),
    _SortItem(AppAssets.uiScoreStar, _SortCategory.star),
    _SortItem(AppAssets.uiScoreStar, _SortCategory.star),
    _SortItem(AppAssets.uiScoreStar, _SortCategory.star),
  ];

  final _natureItems = [
    _SortItem(AppAssets.animalDog, _SortCategory.domestic),
    _SortItem(AppAssets.animalCat, _SortCategory.domestic),
    _SortItem(AppAssets.animalCow, _SortCategory.domestic),
    _SortItem(AppAssets.animalPig, _SortCategory.domestic),
    _SortItem(AppAssets.animalLion, _SortCategory.wild),
    _SortItem(AppAssets.animalTiger, _SortCategory.wild),
    _SortItem(AppAssets.animalElephant, _SortCategory.wild),
    _SortItem(AppAssets.animalGorilla, _SortCategory.wild),
    _SortItem(AppAssets.foodApple, _SortCategory.fruit),
    _SortItem(AppAssets.foodBanana, _SortCategory.fruit),
    _SortItem(AppAssets.foodGrapes, _SortCategory.fruit),
    _SortItem(AppAssets.foodStrawberry, _SortCategory.fruit),
    _SortItem(AppAssets.foodBroccoli, _SortCategory.vegetable),
    _SortItem(AppAssets.foodCarrot, _SortCategory.vegetable),
    _SortItem(AppAssets.foodCorn, _SortCategory.vegetable),
    _SortItem(AppAssets.foodPear, _SortCategory.vegetable),
  ];

  final _extraItems = [
    _SortItem(AppAssets.objRocket, _SortCategory.space),
    _SortItem(AppAssets.objUfoSpaceship, _SortCategory.space),
    _SortItem(AppAssets.naturePlanetEarth, _SortCategory.space),
    _SortItem(AppAssets.objAstronaut, _SortCategory.space),
    _SortItem(AppAssets.animalFish, _SortCategory.ocean),
    _SortItem(AppAssets.animalWhale, _SortCategory.ocean),
    _SortItem(AppAssets.animalOctopus, _SortCategory.ocean),
    _SortItem(AppAssets.animalCrab, _SortCategory.ocean),
  ];

  // ── Level config ────────────────────────────────────────────────────────────
  int get _numCategories {
    if (widget.level <= 2) return 2;
    if (widget.level <= 5) return 3;
    return 4;
  }

  int get _itemsPerCategory {
    if (widget.level <= 1) return 2;
    if (widget.level <= 4) return 3;
    if (widget.level <= 7) return 4;
    return 5;
  }

  bool get _useShapes => widget.level >= 3 && widget.level <= 5;
  bool get _useNature => widget.level >= 6 && widget.level <= 8;
  bool get _useMixed => widget.level >= 9;

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _setupRound();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['sorting'] ?? false;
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
          title: '¡A Clasificar!',
          description: 'Observa la categoría en la parte superior y decide a qué caja pertenece cada objeto.',
          visual: Icon(Icons.category, size: 80, color: Colors.purple),
        ),
        const InstructionStep(
          title: 'Arrastra y Suelta',
          description: 'Arrastra con tu dedo cada objeto a su grupo correcto. ¡Hazlo rápido para multiplicar tus puntos!',
          visual: Icon(Icons.drag_indicator, size: 80, color: Colors.orange),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'sorting');
        }
      }
    });
  }

  @override
  void dispose() {
    _multiplierController.dispose();
    _tipTimer?.cancel();
    super.dispose();
  }

  void _setupRound() {
    _itemsToSort = [];
    late List<_SortItem> pool;

    if (_useMixed) {
      pool = [..._colorItems, ..._shapeItems, ..._natureItems, ..._extraItems];
      _targetCategories = pool.map((e) => e.category).toSet().toList()
        ..shuffle(_rng);
      _targetCategories = _targetCategories.take(_numCategories).toList();
    } else if (_useNature) {
      pool = _natureItems;
      _targetCategories = pool.map((e) => e.category).toSet().toList()
        ..shuffle(_rng);
      _targetCategories = _targetCategories.take(_numCategories).toList();
    } else if (_useShapes) {
      pool = _shapeItems;
      _targetCategories = pool.map((e) => e.category).toSet().toList()
        ..shuffle(_rng);
      _targetCategories = _targetCategories.take(_numCategories).toList();
    } else {
      pool = _colorItems;
      _targetCategories = pool.map((e) => e.category).toSet().toList()
        ..shuffle(_rng);
      _targetCategories = _targetCategories.take(_numCategories).toList();
    }

    for (final cat in _targetCategories) {
      final filtered = pool.where((e) => e.category == cat).toList()
        ..shuffle(_rng);
      _itemsToSort.addAll(filtered.take(_itemsPerCategory));
    }
    _itemsToSort.shuffle(_rng);
    _buckets = {for (final cat in _targetCategories) cat: []};
  }

  bool _isAllSorted() {
    for (final cat in _targetCategories) {
      if ((_buckets[cat]?.length ?? 0) < _itemsPerCategory) return false;
    }
    return _itemsToSort.isEmpty;
  }

  void _triggerError() {
    SoundManager.playError();
    setState(() {
      _errorCount++;
      _consecutiveErrors++;
      if (_lives > 0) _lives--;
    });
    if (_lives == 0) {
      _handleGameOver();
    }
  }

  void _onDrop(_SortItem item, _SortCategory targetCat) {
    if (!_itemsToSort.contains(item) || _isPaused) return;
    final isCorrect = item.category == targetCat;

    if (isCorrect) {
      SoundManager.playSuccess();
      setState(() {
        _consecutiveErrors = 0;
        _itemsToSort.remove(item);
        _buckets[targetCat]!.add(item);
        _sessionScore += 8 * _multiplier;
        if (_multiplier < 5) _multiplier++;
      });

      if (_isAllSorted()) {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (!mounted) return;
          setState(() {
            _roundsCompleted++;
          });
          Future.delayed(const Duration(milliseconds: 600), () {
            if (!mounted) return;
            if (_roundsCompleted >= _totalRounds) {
              _onLevelComplete();
            } else {
              setState(() => _setupRound());
            }
          });
        });
      }
    } else {
      setState(() {
        _multiplier = 1;
        _triggerError();
      });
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
          context, MaterialPageRoute(builder: (_) => SortingGameScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const SortingGameScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onLevelComplete() {
    setState(() => _celebrating = true);
    _addPointsToProfile();

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'sorting', widget.level + 1);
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
                  builder: (_) => SortingGameScreen(level: widget.level + 1))),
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
                      builder: (_) => SortingGameScreen(level: widget.level)));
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
                          SortingGameScreen(level: widget.level + 1)));
            },
          );
        }
      }
    });
  }

  Color _categoryColor(_SortCategory cat) {
    switch (cat) {
      case _SortCategory.red:
        return Colors.red.shade200;
      case _SortCategory.blue:
        return Colors.blue.shade200;
      case _SortCategory.yellow:
        return Colors.yellow.shade300;
      case _SortCategory.green:
        return Colors.green.shade200;
      case _SortCategory.orange:
        return Colors.orange.shade200;
      case _SortCategory.pink:
        return Colors.pink.shade200;
      case _SortCategory.circle:
        return Colors.teal.shade200;
      case _SortCategory.square:
        return Colors.indigo.shade200;
      case _SortCategory.triangle:
        return Colors.lime.shade300;
      case _SortCategory.star:
        return Colors.amber.shade200;
      case _SortCategory.domestic:
        return Colors.brown.shade200;
      case _SortCategory.wild:
        return Colors.orange.shade300;
      case _SortCategory.fruit:
        return Colors.red.shade100;
      case _SortCategory.vegetable:
        return Colors.green.shade100;
      case _SortCategory.space:
        return Colors.blueGrey.shade200;
      case _SortCategory.ocean:
        return Colors.cyan.shade100;
    }
  }

  String _categoryLabel(_SortCategory cat) {
    switch (cat) {
      case _SortCategory.red:
        return 'Rojo';
      case _SortCategory.blue:
        return 'Azul';
      case _SortCategory.yellow:
        return 'Amarillo';
      case _SortCategory.green:
        return 'Verde';
      case _SortCategory.orange:
        return 'Naranja';
      case _SortCategory.pink:
        return 'Rosa';
      case _SortCategory.circle:
        return 'Círculo';
      case _SortCategory.square:
        return 'Cuadrado';
      case _SortCategory.triangle:
        return 'Triángulo';
      case _SortCategory.star:
        return 'Estrella';
      case _SortCategory.domestic:
        return 'Doméstico';
      case _SortCategory.wild:
        return 'Salvaje';
      case _SortCategory.fruit:
        return 'Fruta';
      case _SortCategory.vegetable:
        return 'Verdura';
      case _SortCategory.space:
        return 'Espacio';
      case _SortCategory.ocean:
        return 'Océano';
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

    final criterion = _useMixed
        ? 'Mezclado'
        : (_useNature ? 'Naturaleza' : (_useShapes ? 'Formas' : 'Colores'));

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
          backgroundColor: Colors.purple.shade50,
          appBar: AppBar(
            title: Text(isMultiplayer
                ? 'Clasifica – ${currentProfile?.name ?? ''}'
                : 'Clasifica – Niv ${widget.level}'),
            backgroundColor: Colors.purple.shade600,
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
                  onPressed: _showSortingTip,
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
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Categoría: $criterion',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Text('Ronda ${_roundsCompleted + 1}/$_totalRounds',
                              style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      padding: const EdgeInsets.all(10),
                      constraints: const BoxConstraints(minHeight: 80),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 6)
                          ]),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: _itemsToSort
                            .map((item) => Draggable<_SortItem>(
                                  data: item,
                                  feedback: Material(
                                      color: Colors.transparent,
                                      child: SvgPicture.asset(item.assetPath,
                                          width: 60, height: 60,
                                          colorFilter: item.filterColor != null 
                                            ? ColorFilter.mode(item.filterColor!, BlendMode.srcATop) 
                                            : null)),
                                  childWhenDragging: Opacity(
                                      opacity: 0.3,
                                      child: SvgPicture.asset(item.assetPath,
                                          width: 60, height: 60,
                                          colorFilter: item.filterColor != null 
                                            ? ColorFilter.mode(item.filterColor!, BlendMode.srcATop) 
                                            : null)),
                                  child: SvgPicture.asset(item.assetPath,
                                      width: 60, height: 60,
                                      colorFilter: item.filterColor != null 
                                        ? ColorFilter.mode(item.filterColor!, BlendMode.srcATop) 
                                        : null),
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 800;
                          int crossCount = (widget.level <= 2 && !isWide)
                              ? 2
                              : (isWide ? _targetCategories.length : 2);
                          if (crossCount < 1) crossCount = 2;
                          double aspect = isWide ? 1.0 : 0.85;

                          return GridView.count(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            crossAxisCount: crossCount,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: aspect,
                            children: _targetCategories
                                .map((cat) => DragTarget<_SortItem>(
                                      onAcceptWithDetails: (d) =>
                                          _onDrop(d.data, cat),
                                      builder: (context, candidates, _) {
                                        final hovering = candidates.isNotEmpty;
                                        return AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 200),
                                          decoration: BoxDecoration(
                                            color: (hovering || _tipCategory == cat)
                                                ? _categoryColor(cat)
                                                    .withAlpha(200)
                                                : _categoryColor(cat)
                                                    .withAlpha(100),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                                color: (hovering || _tipCategory == cat)
                                                    ? Colors.purple
                                                    : Colors.grey.shade300,
                                                width: (hovering || _tipCategory == cat) ? 4 : 2),
                                          ),
                                          child: Column(children: [
                                            Container(
                                              width: double.infinity,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                color:
                                                    Colors.white.withAlpha(50),
                                                borderRadius: const BorderRadius
                                                    .vertical(
                                                    top: Radius.circular(18)),
                                              ),
                                              child: Text(_categoryLabel(cat),
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Wrap(
                                                  alignment:
                                                      WrapAlignment.center,
                                                  spacing: 6,
                                                  runSpacing: 6,
                                                  children:
                                                      (_buckets[cat] ?? [])
                                                          .map((item) {
                                                    return Stack(
                                                        alignment: Alignment
                                                            .bottomRight,
                                                        children: [
                                                          SvgPicture.asset(
                                                              item.assetPath,
                                                              width: 40,
                                                              height: 40,
                                                              colorFilter: item.filterColor != null 
                                                                ? ColorFilter.mode(item.filterColor!, BlendMode.srcATop) 
                                                                : null),
                                                          Positioned(
                                                            right: -2,
                                                            bottom: -2,
                                                            child: SvgPicture.asset(
                                                                AppAssets
                                                                    .uiTextCorrect,
                                                                width: 16,
                                                                height: 16),
                                                          ),
                                                        ]);
                                                  }).toList(),
                                                ),
                                              ),
                                            ),
                                          ]),
                                        );
                                      },
                                    ))
                                .toList(),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              PauseOverlay(
                isPaused: _isPaused,
                onResume: () => setState(() => _isPaused = false),
                onMenu: () => Navigator.pop(context),
              ),
              if (_errorCount > 0)
                FailureFlash(key: ValueKey('sort_fail_$_errorCount')),
            ],
          ),
        ),
      ),
    );
  }
  void _showSortingTip() {
    if (_isPaused || _celebrating || _itemsToSort.isEmpty) return;

    // Hint for the first item in the list
    _SortItem targetItem = _itemsToSort.first;

    setState(() {
      _tipCategory = targetItem.category;
    });

    GameNotification.showTip(
      context: context,
      tip: "¡Te ayudo! Prueba poniendo este objeto en la caja de '${_categoryLabel(targetItem.category)}'."
    );

    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted) setState(() => _tipCategory = null);
    });
  }
}
