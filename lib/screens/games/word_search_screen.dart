import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/app_assets.dart';
import '../../providers/app_state_provider.dart';
import '../../widgets/celebration_overlay.dart';

import '../../widgets/animated_multiplier_badge.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../../utils/sound_manager.dart';
import '../../widgets/game_top_bar.dart';
import '../../widgets/game_instructions_dialog.dart';
import '../../widgets/power_up_bar.dart';

class WordSearchScreen extends ConsumerStatefulWidget {
  final int level;
  const WordSearchScreen({super.key, required this.level});

  @override
  ConsumerState<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _FoundWord {
  final String word;
  final List<Point<int>> positions;
  _FoundWord(this.word, this.positions);
}

class _WordSearchScreenState extends ConsumerState<WordSearchScreen>
    with TickerProviderStateMixin {
  final Random _rng = Random();
  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  bool _celebrating = false;
  bool _isPaused = false;

  late int _gridSize;
  late List<List<String>> _grid;
  late List<String> _wordsToFind;
  final Map<String, List<Point<int>>> _wordPositionsMap = {};
  List<_FoundWord> _foundWords = [];
  int _consecutiveErrors = 0;
  Point<int>? _tipPoint;
  Timer? _tipTimer;

  // Selection tracking
  List<Point<int>> _currentSelection = [];
  Offset? _startPos;
  Offset? _currentPos;

  late AnimationController _multiplierController;

  final Map<String, List<String>> _categories = {
    'Colores': [
      'ROJO', 'AZUL', 'VERDE', 'AMARILLO', 'ROSA', 'CAFE', 'GRIS', 'NEGRO', 'BLANCO', 'MORADO',
      'VIOLETA', 'NARANJA', 'TURQUESA', 'DORADO', 'PLATEADO'
    ],
    'Países': [
      'MEXICO', 'ESPAÑA', 'PERU', 'CHILE', 'BRASIL', 'ITALIA', 'FRANCIA', 'CANADA', 'JAPON', 'CHINA',
      'ALEMANIA', 'EGIPTO', 'INDIA', 'RUSIA', 'SUECIA'
    ],
    'Animales': [
      'PERRO', 'GATO', 'LEON', 'TIGRE', 'CEBRA', 'MONO', 'VACA', 'PATO', 'LOBO', 'ZORRO',
      'GORILA', 'JIRAFA', 'PANTERA', 'CONEJO', 'ARDILLA'
    ],
    'Frutas': [
      'MANZANA', 'PERA', 'UVA', 'COCO', 'PIÑA', 'FRESA', 'MANGO', 'LIMON', 'CEREZA', 'SANDIA',
      'PLATANO', 'NARANJA', 'DURAZNO', 'CIRUELA', 'GRANADA'
    ],
    'Objetos': [
      'MESA', 'SILLA', 'LIBRO', 'LAPIZ', 'RELOJ', 'CAMARA', 'LAMPARA', 'MALETA', 'PELOTA', 'DADO',
      'TELEFONO', 'CUADERNO', 'MOCHILA', 'VENTANA', 'PUERTA'
    ],
    'Clima': [
      'SOL', 'LLUVIA', 'NIEVE', 'VIENTO', 'NUBE', 'RAYO', 'TRUENO', 'NIEBLA', 'CALOR', 'FRIO',
      'TORMENTA', 'GRANIZO', 'HUMEDAD', 'ARCOIRIS', 'TORNADO'
    ],
    'Espacio': [
      'LUNA', 'MARTE', 'SOL', 'ASTRO', 'COMETA', 'COHETE', 'NAVIO', 'GALAXIA', 'ESTRELLA', 'ORBITA',
      'PLANETA', 'NEBULOSA', 'METEORO', 'UNIVERSO', 'ECLIPSE'
    ],
    'Océano': [
      'DELFIN', 'BALLENA', 'TIBURON', 'PULPO', 'CORAL', 'ARENA', 'CONCHA', 'PERLA', 'OLAS', 'PECES',
      'MEDUSA', 'TORTUGA', 'CALAMAR', 'LANGOSTA', 'ESTRELLA'
    ],
    'Escuela': [
      'AULA', 'LIBRO', 'FORO', 'TAREA', 'MAPA', 'REGLA', 'PLUMA', 'HOJA', 'NOTAS', 'BECAS',
      'RECREO', 'LECTURA', 'CIENCIAS', 'EXAMEN', 'DIBUJO'
    ],
    'Cuerpo': [
      'BRAZO', 'MANO', 'PIERNA', 'PIE', 'DEDO', 'OJO', 'BOCA', 'NARIZ', 'PELO', 'OREJA',
      'CABEZA', 'HOMBRO', 'RODILLA', 'ESPALDA', 'CUELLO'
    ],
  };

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _setupLevel();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['word_search'] ?? false;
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
          title: '¡A Buscar Palabras!',
          description: 'Busca las palabras de la lista roja escondidas en la cuadrícula.',
          visual: Icon(Icons.search, size: 80, color: Colors.blueAccent),
        ),
        const InstructionStep(
          title: 'Desliza para Seleccionar',
          description: 'Toca la primera letra y arrastra tu dedo hasta dibujar una línea sobre toda la palabra.',
          visual: Icon(Icons.swipe, size: 80, color: Colors.green),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'word_search');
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

  void _setupLevel() {
    // Start with grid 8x8 at level 1, grow with level
    _gridSize = 7 + (widget.level);
    if (_gridSize > 14) _gridSize = 14;

    // Words count: 5 at level 1, +2 each level
    int wordCount = 5 + (widget.level - 1) * 2;
    if (wordCount > 15) wordCount = 15;

    // Pick a random category
    String categoryKey =
        _categories.keys.elementAt(_rng.nextInt(_categories.length));
    List<String> pool = List.from(_categories[categoryKey]!);
    pool.shuffle(_rng);

    // Select words that fit in grid
    _wordsToFind =
        pool.where((w) => w.length <= _gridSize).take(wordCount).toList();

    _generateGrid();
    _foundWords = [];
    _currentSelection = [];
    _multiplier = 1;
  }

  void _generateGrid() {
    // Fill with empty placeholders
    _grid =
        List.generate(_gridSize, (_) => List.generate(_gridSize, (_) => ''));
    _wordPositionsMap.clear();

    for (String word in _wordsToFind) {
      bool placed = false;
      int attempts = 0;
      while (!placed && attempts < 100) {
        attempts++;
        int row = _rng.nextInt(_gridSize);
        int col = _rng.nextInt(_gridSize);
        int dirX = _rng.nextInt(2); // 0: horizontal, 1: vertical
        int dx = dirX == 0 ? 1 : 0;
        int dy = dirX == 1 ? 1 : 0;

        // Check if fits
        if (row + dy * (word.length - 1) < _gridSize &&
            col + dx * (word.length - 1) < _gridSize) {
          bool conflict = false;
          for (int i = 0; i < word.length; i++) {
            String charAt = _grid[row + i * dy][col + i * dx];
            if (charAt != '' && charAt != word[i]) {
              conflict = true;
              break;
            }
          }

          if (!conflict) {
            List<Point<int>> positions = [];
            for (int i = 0; i < word.length; i++) {
              int r = row + i * dy;
              int c = col + i * dx;
              _grid[r][c] = word[i];
              positions.add(Point(c, r));
            }
            _wordPositionsMap[word] = positions;
            placed = true;
          }
        }
      }
    }

    // Fill remaining with random letters
    const alphabet = 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ';
    for (int r = 0; r < _gridSize; r++) {
      for (int c = 0; c < _gridSize; c++) {
        if (_grid[r][c] == '') {
          _grid[r][c] = alphabet[_rng.nextInt(alphabet.length)];
        }
      }
    }
  }

  void _onPanStart(
      DragStartDetails details, BoxConstraints constraints, double cellSize) {
    if (_celebrating || _isPaused) return;
    setState(() {
      _startPos = details.localPosition;
      _currentPos = details.localPosition;
      _updateSelection(cellSize);
    });
  }

  void _onPanUpdate(
      DragUpdateDetails details, BoxConstraints constraints, double cellSize) {
    if (_celebrating || _startPos == null || _isPaused) return;
    setState(() {
      _currentPos = details.localPosition;
      _updateSelection(cellSize);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_celebrating || _startPos == null || _isPaused) return;

    String selectedText = _currentSelection.map((p) => _grid[p.y][p.x]).join();
    String reversedSelectedText = selectedText.split('').reversed.join();

    bool found = false;
    String matchedWord = "";

    if (_wordsToFind.contains(selectedText) &&
        !_foundWords.any((f) => f.word == selectedText)) {
      matchedWord = selectedText;
      found = true;
    } else if (_wordsToFind.contains(reversedSelectedText) &&
        !_foundWords.any((f) => f.word == reversedSelectedText)) {
      matchedWord = reversedSelectedText;
      found = true;
    }

    if (found) {
      SoundManager.playSuccess();
      setState(() {
        _consecutiveErrors = 0;
        _foundWords.add(_FoundWord(matchedWord, List.from(_currentSelection)));
        _sessionScore += (matchedWord.length * 5) * _multiplier;
        if (_multiplier < 5) _multiplier++;
      });

      if (_foundWords.length == _wordsToFind.length) {
        ref.read(gameStreakProvider.notifier).addHit(context);
        _onLevelComplete();
      } else {
        ref.read(gameStreakProvider.notifier).addHit(context);
      }
    } else if (_currentSelection.isNotEmpty) {
      setState(() {
        _multiplier = 1;
      });
      _triggerError();
    }

    setState(() {
      _startPos = null;
      _currentPos = null;
      _currentSelection = [];
    });
  }

  void _updateSelection(double cellSize) {
    if (_startPos == null || _currentPos == null) return;

    int startCol = (_startPos!.dx / cellSize).floor().clamp(0, _gridSize - 1);
    int startRow = (_startPos!.dy / cellSize).floor().clamp(0, _gridSize - 1);
    int currentCol =
        (_currentPos!.dx / cellSize).floor().clamp(0, _gridSize - 1);
    int currentRow =
        (_currentPos!.dy / cellSize).floor().clamp(0, _gridSize - 1);

    List<Point<int>> newSelection = [];

    // Orthogonal or Diagonal selection logic
    int dx = (currentCol - startCol).abs();
    int dy = (currentRow - startRow).abs();

    if (currentRow == startRow) {
      // Horizontal
      int step = currentCol >= startCol ? 1 : -1;
      for (int c = startCol; c != currentCol + step; c += step) {
        newSelection.add(Point(c, startRow));
      }
    } else if (currentCol == startCol) {
      // Vertical
      int step = currentRow >= startRow ? 1 : -1;
      for (int r = startRow; r != currentRow + step; r += step) {
        newSelection.add(Point(startCol, r));
      }
    } else if (dx == dy) {
      // Diagonal
      int stepX = currentCol >= startCol ? 1 : -1;
      int stepY = currentRow >= startRow ? 1 : -1;
      for (int i = 0; i <= dx; i++) {
        newSelection.add(Point(startCol + i * stepX, startRow + i * stepY));
      }
    } else {
      // Just select the first cell if it's not a clear line yet
      newSelection.add(Point(startCol, startRow));
    }

    _currentSelection = newSelection;
  }

  void _triggerError() {
    // Escudo Protector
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
      _consecutiveErrors++;
      if (_lives > 0) _lives--;
      ref.read(gameStreakProvider.notifier).resetStreak();
    });
    if (_lives == 0) _handleGameOver();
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
          context, MaterialPageRoute(builder: (_) => WordSearchScreen(level: widget.level))),
      onRestartFromStart: () => Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const WordSearchScreen(level: 1))),
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onLevelComplete() {
    setState(() => _celebrating = true);
    _addPointsToProfile();

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'word_search', widget.level + 1);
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
                  builder: (_) => WordSearchScreen(level: widget.level + 1))),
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
                      builder: (_) => WordSearchScreen(level: widget.level)));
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
                          WordSearchScreen(level: widget.level + 1)));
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
                ? 'Sopa – ${currentProfile?.name ?? ''}'
                : 'Sopa de Letras – Niv ${widget.level}'),
            backgroundColor: Colors.blue.shade600,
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
                  onPressed: _showWordSearchTip,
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
                    _buildWordList(),
                    Expanded(
                      child: _buildGridArea(),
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
                FailureFlash(key: ValueKey('wordsearch_fail_$_errorCount')),
              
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
    // Find a word not yet found
    String? target;
    for (var w in _wordsToFind) {
      if (!_foundWords.any((f) => f.word == w)) {
        target = w;
        break;
      }
    }

    if (target == null) return;

    final profile = ref.read(activeProfileProvider);
    if (profile == null) return;

    ref.read(profilesProvider.notifier).useItem(profile.id, 'wand');
    ref.read(activePowerUpProvider.notifier).state = null;
    ref.read(sfxProvider.notifier).playIndependentSfx('audio/magic_wand.wav');

    // Reveal the whole word temporarily
    final positions = _wordPositionsMap[target]!;
    setState(() {
       _foundWords.add(_FoundWord(target!, List.from(positions)));
       _sessionScore += (target.length * 5);
    });

    if (_foundWords.length == _wordsToFind.length) {
      _onLevelComplete();
    }
  }

  Widget _buildWordList() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: _wordsToFind.map((w) {
          bool isFound = _foundWords.any((f) => f.word == w);
          return Opacity(
            opacity: isFound ? 0.3 : 1.0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isFound ? Colors.grey : Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(w,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    decoration: isFound ? TextDecoration.lineThrough : null,
                  )),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGridArea() {
    return LayoutBuilder(builder: (context, constraints) {
      double minDim = min(constraints.maxWidth, constraints.maxHeight);
      double cellSize = (minDim - 20) / _gridSize;
      double boardDim = cellSize * _gridSize;

      return Center(
        child: Container(
          width: boardDim,
          height: boardDim,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)
            ],
          ),
          child: GestureDetector(
            onPanStart: (d) => _onPanStart(d, constraints, cellSize),
            onPanUpdate: (d) => _onPanUpdate(d, constraints, cellSize),
            onPanEnd: _onPanEnd,
            child: Stack(
              children: [
                // Highlight found words with different colors
                ..._foundWords.map((f) => _buildSelectionLine(
                    f.positions, cellSize, Colors.green.withAlpha(80), true)),

                // Highlight current selection
                if (_currentSelection.isNotEmpty)
                  _buildSelectionLine(_currentSelection, cellSize,
                      Colors.blue.withAlpha(120), false),

                // Letters
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _gridSize,
                  ),
                  itemCount: _gridSize * _gridSize,
                  itemBuilder: (context, index) {
                    int r = index ~/ _gridSize;
                    int c = index % _gridSize;
                    bool isSelected =
                        _currentSelection.any((p) => p.x == c && p.y == r);
                    bool isTip = _tipPoint != null && _tipPoint!.x == c && _tipPoint!.y == r;
                    return Container(
                      decoration: BoxDecoration(
                        color: isTip ? Colors.yellow.withAlpha(150) : Colors.transparent,
                        shape: BoxShape.circle,
                        border: isTip ? Border.all(color: Colors.orange, width: 2) : null,
                      ),
                      child: Center(
                        child: Text(
                          _grid[r][c],
                          style: TextStyle(
                            fontSize: cellSize * 0.5,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.blue.shade800
                                : (isTip ? Colors.orange.shade900 : Colors.black87),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSelectionLine(
      List<Point<int>> spots, double cellSize, Color color, bool permanent) {
    if (spots.isEmpty) return Container();

    // Find if it's horizontal, vertical or diagonal
    Point<int> start = spots.first;
    Point<int> end = spots.last;

    double x1 = start.x * cellSize + cellSize / 2;
    double y1 = start.y * cellSize + cellSize / 2;
    double x2 = end.x * cellSize + cellSize / 2;
    double y2 = end.y * cellSize + cellSize / 2;

    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _LinePainter(x1, y1, x2, y2, cellSize * 0.7, color),
        ),
      ),
    );
  }
  void _showWordSearchTip() {
    if (_isPaused || _celebrating) return;

    // Find a word not yet found
    String? targetWord;
    for (var w in _wordsToFind) {
      if (!_foundWords.any((f) => f.word == w)) {
        targetWord = w;
        break;
      }
    }

    if (targetWord == null || !_wordPositionsMap.containsKey(targetWord)) return;

    // Hint: show first letter
    Point<int> firstLetter = _wordPositionsMap[targetWord]!.first;

    setState(() {
      _tipPoint = firstLetter;
    });

    GameNotification.showTip(
      context: context,
      tip: "¡Te ayudo! La palabra '$targetWord' empieza por aquí."
    );

    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted) setState(() => _tipPoint = null);
    });
  }
}

class _LinePainter extends CustomPainter {
  final double x1, y1, x2, y2, thickness;
  final Color actualColor;

  _LinePainter(
      this.x1, this.y1, this.x2, this.y2, this.thickness, this.actualColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = actualColor
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
