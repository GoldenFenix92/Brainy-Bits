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

// ── Color data ──────────────────────────────────────────────────────────────

class _ColorData {
  final String name;
  final Color color;
  final String assetPath;
  const _ColorData(this.name, this.color, this.assetPath);
}

const List<_ColorData> _basicColors = [
  _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple),
  _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
  _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar),
  _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen),
];

const List<_ColorData> _intermediateColors = [
  _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple),
  _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
  _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar),
  _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen),
  _ColorData('Naranja', Color(0xFFFB8C00), AppAssets.foodOrange),
  _ColorData('Morado', Color(0xFF8E24AA), AppAssets.foodGrapesPurple),
];

const List<_ColorData> _allColors = [
  _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple),
  _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
  _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar),
  _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen),
  _ColorData('Naranja', Color(0xFFFB8C00), AppAssets.foodOrange),
  _ColorData('Morado', Color(0xFF8E24AA), AppAssets.foodGrapesPurple),
  _ColorData('Rosa', Color(0xFFE91E63), AppAssets.natureFlowerPink),
  _ColorData('Café', Color(0xFF795548), AppAssets.foodChocolate),
  _ColorData('Celeste', Color(0xFF29B6F6), AppAssets.natureCloud),
  _ColorData('Gris', Color(0xFF9E9E9E), AppAssets.animalElephant),
];

class _MixChallenge {
  final _ColorData c1, c2, result;
  const _MixChallenge(this.c1, this.c2, this.result);
}

final List<_MixChallenge> _mixChallenges = [
  const _MixChallenge(
    _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple),
    _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar),
    _ColorData('Naranja', Color(0xFFFB8C00), AppAssets.foodOrange),
  ),
  const _MixChallenge(
    _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
    _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar),
    _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen),
  ),
  const _MixChallenge(
    _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple),
    _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
    _ColorData('Morado', Color(0xFF8E24AA), AppAssets.foodGrapesPurple),
  ),
  const _MixChallenge(
    _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue),
    _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen),
    _ColorData('Celeste', Color(0xFF29B6F6), AppAssets.natureCloud),
  ),
];

class _ColorTarget {
  final String assetPath;
  final _ColorData correctColor;
  const _ColorTarget(this.assetPath, this.correctColor);
}

const List<_ColorTarget> _targets = [
  _ColorTarget(AppAssets.foodApple, _ColorData('Rojo', Color(0xFFE53935), AppAssets.foodApple)),
  _ColorTarget(AppAssets.natureLeafGreen, _ColorData('Verde', Color(0xFF43A047), AppAssets.natureLeafGreen)),
  _ColorTarget(AppAssets.natureOceanWave, _ColorData('Azul', Color(0xFF1E88E5), AppAssets.objShapeCircleBlue)),
  _ColorTarget(AppAssets.natureSun, _ColorData('Amarillo', Color(0xFFFDD835), AppAssets.uiGlowStar)),
  _ColorTarget(AppAssets.foodOrange, _ColorData('Naranja', Color(0xFFFB8C00), AppAssets.foodOrange)),
  _ColorTarget(AppAssets.foodGrapesPurple, _ColorData('Morado', Color(0xFF8E24AA), AppAssets.foodGrapesPurple)),
  _ColorTarget(AppAssets.natureFlowerPink, _ColorData('Rosa', Color(0xFFE91E63), AppAssets.natureFlowerPink)),
  _ColorTarget(AppAssets.foodChocolate, _ColorData('Café', Color(0xFF795548), AppAssets.foodChocolate)),
  _ColorTarget(AppAssets.natureCloud, _ColorData('Celeste', Color(0xFF29B6F6), AppAssets.natureCloud)),
  _ColorTarget(AppAssets.animalElephant, _ColorData('Gris', Color(0xFF9E9E9E), AppAssets.animalElephant)),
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
  List<_ColorData> get _currentPool {
    if (widget.level <= 4) return _basicColors;
    if (widget.level <= 7) return _intermediateColors;
    return _allColors;
  }
  bool get _isDragMode => widget.level <= 4;
  bool get _isIdentifyMode => widget.level >= 5 && widget.level <= 8;

  late _ColorTarget _currentTarget;
  late List<_ColorData> _colorOptions;
  Color? _droppedColor;
  bool _dragAnswered = false;
  late _ColorData _currentColor;
  late List<_ColorData> _identifyOptions;
  _ColorData? _selectedColor;
  bool _identifyAnswered = false;
  late _MixChallenge _currentMix;
  _ColorData? _mixResult;
  bool _mixAnswered = false;
  List<_ColorData> _mixOptions = [];

  late AnimationController _handCtrl;
  late Animation<Offset> _handAnim;
  late Animation<double> _handOpacity;
  late AnimationController _multiplierController;

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
    _generateQuestion();
    _handCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _handAnim = Tween<Offset>(begin: const Offset(0, 240), end: const Offset(0, 20)).animate(CurvedAnimation(parent: _handCtrl, curve: Curves.easeInOut));
    _handOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20),
    ]).animate(_handCtrl);
    if (_isDragMode && widget.level == 1) _handCtrl.repeat();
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
      final pool = _targets.where((t) => _currentPool.any((c) => c.name == t.correctColor.name)).toList();
      _currentTarget = pool[_rng.nextInt(pool.length)];
      final wrongOptions = _currentPool.where((c) => c.name != _currentTarget.correctColor.name).toList()..shuffle(_rng);
      int currentCount = 2 + (_questionsAnswered ~/ 2);
      if (currentCount > _currentPool.length) currentCount = _currentPool.length;
      _colorOptions = [_currentTarget.correctColor, ...wrongOptions.take(currentCount - 1)]..shuffle(_rng);
      _droppedColor = null;
      _dragAnswered = false;
    } else if (_isIdentifyMode) {
      _currentColor = _currentPool[_rng.nextInt(_currentPool.length)];
      final opts = _currentPool.where((c) => c.name != _currentColor.name).toList()..shuffle(_rng);
      int currentCount = 2 + (_questionsAnswered ~/ 2);
      if (currentCount > _currentPool.length) currentCount = _currentPool.length;
      _identifyOptions = [_currentColor, ...opts.take(currentCount - 1)]..shuffle(_rng);
      _selectedColor = null;
      _identifyAnswered = false;
    } else {
      _currentMix = _mixChallenges[_rng.nextInt(_mixChallenges.length)];
      final wrong = _allColors.where((c) => c.name != _currentMix.result.name).toList()..shuffle(_rng);
      _mixOptions = [_currentMix.result, ...wrong.take(3)]..shuffle(_rng);
      _mixResult = null;
      _mixAnswered = false;
    }
    if (_hasTimer) _startTimer(isNextQuestion: isNext);
  }

  void _startTimer({bool isNextQuestion = false}) {
    _timer?.cancel();
    if (!isNextQuestion) {
      _timeLeft = _timerLimit;
    }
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
    if (_dragAnswered || _identifyAnswered || _mixAnswered) return;
    setState(() {
      _dragAnswered = true;
      _identifyAnswered = true;
      _mixAnswered = true;
      _multiplier = 1;
    });
    _triggerError();
    if (_lives > 0) Future.delayed(const Duration(milliseconds: 1000), _next);
  }

  void _handleCorrect() {
    SoundManager.playSuccess();
    _sessionScore += 10 * _multiplier;
    if (_multiplier < 5) _multiplier++;
    if (_hasTimer) {
      setState(() {
        _timeLeft += 3; // +3s for correct
        _bonusSeconds = 3;
        _bonusTriggerKey = UniqueKey();
      });
    }
  }

  void _triggerError() {
    SoundManager.playError();
    setState(() {
      _multiplier = 1;
      _errorCount++;
      if (_lives > 0) _lives--;
    });
    if (_lives == 0) {
      _timer?.cancel();
      _handleGameOver();
    }
  }

  void _handleWrong() { _timer?.cancel(); _triggerError(); }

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
      onRestart: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ColorGameScreen(level: 1))),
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
    final isCorrect = _droppedColor == _currentTarget.correctColor.color;
    return Listener(
      onPointerDown: (_) { if (!_isInteracting) setState(() => _isInteracting = true); },
      onPointerUp: (_) { if (_isInteracting) setState(() => _isInteracting = false); },
      onPointerCancel: (_) { if (_isInteracting) setState(() => _isInteracting = false); },
      child: Column(
        children: [
          const SizedBox(height: 10),
          const Text('¡Arrastra el color correcto sobre el objeto!', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              DragTarget<_ColorData>(
                onAcceptWithDetails: (details) {
                  if (_dragAnswered || _isPaused) return;
                  final dropped = details.data;
                  final correct = dropped.name == _currentTarget.correctColor.name;
                  setState(() { _droppedColor = dropped.color; _dragAnswered = true; });
                  if (correct) { _handleCorrect(); } else { _handleWrong(); }
                  if (_lives > 0 || correct) Future.delayed(const Duration(milliseconds: 1200), _next);
                },
                builder: (context, candidates, rejected) {
                  final hovering = candidates.isNotEmpty;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 180, height: 180,
                    decoration: BoxDecoration(
                      color: _droppedColor ?? (_dragAnswered ? Colors.grey.shade200 : Colors.grey.shade100),
                      shape: BoxShape.circle,
                      border: Border.all(color: hovering ? Colors.white : (_dragAnswered ? (isCorrect ? Colors.green : Colors.red) : Colors.grey.shade400), width: hovering ? 4 : 2.5),
                      boxShadow: [BoxShadow(color: (_droppedColor ?? Colors.grey).withAlpha(hovering ? 200 : 100), blurRadius: hovering ? 24 : 12)],
                    ),
                    child: Center(
                      child: SvgPicture.asset(_currentTarget.assetPath, width: 100, height: 100),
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
                        child: const Icon(Icons.pan_tool_alt, size: 70, color: Colors.indigoAccent),
                      ),
                    );
                  },
                ),
            ],
          ),
          if (_dragAnswered)
            Padding(
               padding: const EdgeInsets.only(top: 10),
               child: Text(isCorrect ? '¡Correcto! ✅' : '¡Era ${_currentTarget.correctColor.name}! ❌', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isCorrect ? Colors.green : Colors.red)),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const Text('Arrastra el color correcto:', style: TextStyle(fontSize: 13, color: Colors.black45)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14, runSpacing: 14,
                  alignment: WrapAlignment.center,
                  children: _colorOptions.map((c) {
                    return Draggable<_ColorData>(
                      data: c,
                      feedback: _ColorBucket(data: c, size: 70, opacity: 0.85),
                      childWhenDragging: _ColorBucket(data: c, size: 64, opacity: 0.3),
                      child: _ColorBucket(data: c, size: 64),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildIdentifyMode() {
    return Column(
      children: [
        const SizedBox(height: 10),
        const Spacer(),
        Container(
          width: 160, height: 160,
          decoration: BoxDecoration(
            color: _currentColor.color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: _currentColor.color.withAlpha(160), blurRadius: 24)],
          ),
          child: Center(child: SvgPicture.asset(_currentColor.assetPath, width: 80, height: 80)),
        ),
        const SizedBox(height: 18),
        const Text('¿De qué color es?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12, runSpacing: 12,
          alignment: WrapAlignment.center,
          children: _identifyOptions.map((c) {
            Color border = !_identifyAnswered ? Colors.transparent : (c.name == _currentColor.name ? Colors.green : (c == _selectedColor ? Colors.red : Colors.transparent));
            return GestureDetector(
              onTap: () {
                if (_identifyAnswered || _isPaused) return;
                final correct = c.name == _currentColor.name;
                setState(() { _identifyAnswered = true; _selectedColor = c; });
                if (correct) { _handleCorrect(); } else { _handleWrong(); }
                if (_lives > 0 || correct) Future.delayed(const Duration(milliseconds: 900), _next);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: c.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border, width: 3),
                  boxShadow: [BoxShadow(color: c.color.withAlpha(120), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: Text(c.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            );
          }).toList(),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildMixMode() {
    return Column(
      children: [
        const SizedBox(height: 10),
        const Spacer(),
        const Text('¿Qué color obtienes al mezclar?', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ColorCircle(color: _currentMix.c1.color, assetPath: _currentMix.c1.assetPath, label: _currentMix.c1.name, size: 80),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('+', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold))),
            _ColorCircle(color: _currentMix.c2.color, assetPath: _currentMix.c2.assetPath, label: _currentMix.c2.name, size: 80),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('=', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold))),
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: _mixResult?.color ?? Colors.grey.shade200,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade400, width: 2),
                boxShadow: _mixResult != null ? [BoxShadow(color: _mixResult!.color.withAlpha(140), blurRadius: 16)] : null,
              ),
              child: Center(
                child: _mixResult != null 
                    ? SvgPicture.asset(_mixResult!.assetPath, width: 40, height: 40)
                    : Text('?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.grey.shade400)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12, runSpacing: 12,
          alignment: WrapAlignment.center,
          children: _mixOptions.map((c) {
            Color border = !_mixAnswered ? Colors.transparent : (c.name == _currentMix.result.name ? Colors.white : (c == _mixResult && c.name != _currentMix.result.name ? Colors.red : Colors.transparent));
            return GestureDetector(
              onTap: () {
                if (_mixAnswered || _isPaused) return;
                final correct = c.name == _currentMix.result.name;
                setState(() { _mixAnswered = true; _mixResult = c; });
                if (correct) { _handleCorrect(); } else { _handleWrong(); setState(() => _mixResult = _currentMix.result); }
                if (_lives > 0 || correct) Future.delayed(const Duration(milliseconds: 1100), _next);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: c.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: 3.5),
                  boxShadow: [BoxShadow(color: c.color.withAlpha(130), blurRadius: 8)],
                ),
                child: Center(
                    child: Text(c.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))),
              ),
            );
          }).toList(),
        ),
        const Spacer(),
      ],
    );
  }


  void _onLevelComplete() {
    _timer?.cancel();
    _addPointsToProfile();
    setState(() => _celebrating = true);
    final isMultiplayer = ref.read(isMultiplayerModeProvider);
    final currentTurn = ref.read(currentPlayerTurnProvider);
    final profiles = ref.read(profilesProvider);
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      setState(() => _celebrating = false);
      if (!isMultiplayer) {
        GameNotification.showLevelComplete(context: context, level: widget.level, score: _sessionScore, hasNextLevel: widget.level < 10, onMenu: () => Navigator.pop(context), onNextLevel: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ColorGameScreen(level: widget.level + 1))));
      } else {
        if (currentTurn == 0) {
          GameNotification.showTurnChange(context: context, p1Name: profiles[0].name, sessionScore: _sessionScore, p2Name: profiles[1].name, p2AvatarPath: profiles[1].localAvatarPath, p2AvatarUrl: profiles[1].avatarUrl, onNextTurn: () { ref.read(currentPlayerTurnProvider.notifier).state = 1; Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ColorGameScreen(level: widget.level))); });
        } else {
          int p1Score = ref.read(player1ScoreProvider);
          GameNotification.showWinner(context: context, p1Name: profiles[0].name, p1Score: p1Score, p2Name: profiles[1].name, p2Score: _sessionScore, level: widget.level, hasNextLevel: widget.level < 10, onMenu: () => Navigator.pop(context), onNextLevel: () { ref.read(currentPlayerTurnProvider.notifier).state = 0; ref.read(player1ScoreProvider.notifier).state = 0; ref.read(player2ScoreProvider.notifier).state = 0; Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ColorGameScreen(level: widget.level + 1))); });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMultiplayer = ref.watch(isMultiplayerModeProvider);
    final profiles = ref.watch(profilesProvider);
    final currentTurn = ref.watch(currentPlayerTurnProvider);
    final currentProfile = isMultiplayer ? (profiles.isNotEmpty ? profiles[currentTurn] : null) : ref.watch(activeProfileProvider);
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
          title: Text(isMultiplayer ? 'Colores – ${currentProfile?.name ?? ''}' : 'Colores – Nivel ${widget.level}'),
          backgroundColor: isMultiplayer ? Colors.deepPurpleAccent : Colors.pink,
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
            IconButton(icon: const Icon(Icons.pause, size: 28), onPressed: () { if (!_celebrating && _lives > 0) setState(() => _isPaused = true); }),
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
                    child: widget.level <= 4
                        ? _buildDragMode()
                        : (widget.level <= 8 ? _buildIdentifyMode() : _buildMixMode()),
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
              FailureFlash(key: ValueKey('cl_fail_$_errorCount')),
          ],
        ),
      ),
    ),
   );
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
      width: size, height: size,
      decoration: BoxDecoration(color: data.color.withValues(alpha: opacity), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: [BoxShadow(color: data.color.withAlpha(100), blurRadius: 6, offset: const Offset(0, 2))]),
      child: Center(child: SvgPicture.asset(data.assetPath, width: size * 0.5, height: size * 0.5)),
    );
  }
}

class _ColorCircle extends StatelessWidget {
  final Color color;
  final String assetPath;
  final String label;
  final double size;
  const _ColorCircle({required this.color, required this.assetPath, required this.label, required this.size});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size, height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: color.withAlpha(140), blurRadius: 12)]),
          child: Center(child: SvgPicture.asset(assetPath, width: size * 0.5, height: size * 0.5)),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
