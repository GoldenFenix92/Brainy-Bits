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
import '../../widgets/game_top_bar.dart';
import '../../utils/sound_manager.dart';
import '../../widgets/game_instructions_dialog.dart';
import '../../widgets/power_up_bar.dart';

class CrosswordScreen extends ConsumerStatefulWidget {
  final int level;
  const CrosswordScreen({super.key, required this.level});

  @override
  ConsumerState<CrosswordScreen> createState() => _CrosswordScreenState();
}

class _CrosswordCell {
  final int x, y;
  final String char;
  bool isFound = false;
  _CrosswordCell(this.x, this.y, this.char);
}

class _CrosswordWord {
  final int number;
  final String word;
  final String hint;
  final List<_CrosswordCell> cells;
  final bool isVertical;
  bool isFullyFound = false;
  bool isIncorrectFlash = false;
  bool isCorrectFlash = false;
  _CrosswordWord(this.number, this.word, this.hint, this.cells, this.isVertical);
}

class _CrosswordScreenState extends ConsumerState<CrosswordScreen> with SingleTickerProviderStateMixin {
  final Random _rng = Random();
  int _sessionScore = 0;
  int _multiplier = 1;
  int _lives = 5;
  int _errorCount = 0;
  bool _celebrating = false;
  bool _isPaused = false;
  int _consecutiveErrors = 0;
  _CrosswordCell? _tipCell;
  Timer? _tipTimer;

  late int _gridSize;
  late List<List<_CrosswordCell?>> _grid;
  late List<_CrosswordWord> _words;
  _CrosswordWord? _selectedWordForSuggestions;
  
  late AnimationController _multiplierController;
  
  final Map<String, Map<String, String>> _wordPool = {
    'Naturaleza': {'SOL': 'Aparece de día', 'ARBOL': 'Tiene hojas verdes', 'LUNA': 'Brilla de noche', 'FLOR': 'Huele muy bien', 'NUBE': 'Es blanca y flota', 'MAR': 'Agua salada'},
    'Hogar': {'CASA': 'Donde vivimos', 'MESA': 'Donde comemos', 'CAMA': 'Donde dormimos', 'SILLA': 'Para sentarse', 'PUERTA': 'Para entrar', 'LLAVE': 'Para abrir'},
    'Escuela': {'LIBRO': 'Para leer', 'LAPIZ': 'Para escribir', 'REGLA': 'Para medir', 'PATIO': 'Para jugar', 'CLASE': 'Donde aprendemos', 'TAREA': 'Para casa'},
    'Frutas': {'PERA': 'Fruta verde', 'UVA': 'Es pequeña y morada', 'PIÑA': 'Tiene corona', 'COCO': 'Es duro por fuera', 'MANGO': 'Es muy dulce', 'Fresa': 'Roja con puntitos'},
    'Animales': {'GATO': 'Maúlla', 'PERRO': 'Ladra', 'VACA': 'Da leche', 'PATO': 'Dice cua', 'LEON': 'El rey', 'LOBO': 'Aúlla'},
    'Clima': {'SOL': 'Hace calor', 'NIEVE': 'Es fría', 'RAYO': 'Luz del cielo', 'TRUENO': 'Sonido fuerte', 'LLUVIA': 'Cae agua', 'VIENTO': 'Mueve hojas'},
    'Cuerpo': {'OJO': 'Para ver', 'MANO': 'Para tocar', 'PIE': 'Para caminar', 'BOCA': 'Para hablar', 'DEDO': 'Para señalar', 'OREJA': 'Para oír'},
    'Espacio': {'LUNA': 'Satélite', 'MARTE': 'Planeta rojo', 'ASTRO': 'Cuerpo celeste', 'COMETA': 'Tiene cola', 'COHETE': 'Viaja al espacio', 'SOL': 'Nuestra estrella'},
    'Colores': {'ROJO': 'Color fresa', 'AZUL': 'Color cielo', 'VERDE': 'Color pasto', 'ROSA': 'Color cerdito', 'GRIS': 'Color elefante', 'CAFE': 'Color tronco'},
    'Comida': {'PAN': 'De trigo', 'PIZZA': 'Con queso', 'SOPA': 'Plato caliente', 'PASTA': 'De Italia', 'AGUA': 'Para beber', 'POLLO': 'Es carne'},
  };

  @override
  void initState() {
    super.initState();
    _multiplierController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _setupLevel();

    if (widget.level == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown['crossword'] ?? false;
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
          title: 'Sigue las Pistas',
          description: 'Lee las descripciones en la parte inferior para descubrir la palabra secreta.',
          visual: Icon(Icons.wb_incandescent_outlined, size: 80, color: Colors.amber),
        ),
        const InstructionStep(
          title: 'Arrastra y Suelta',
          description: 'Arrastra la palabra correcta desde las opciones debajo hasta su lugar en la cuadrícula.',
          visual: Icon(Icons.drag_indicator, size: 80, color: Colors.purple),
        ),
      ]
    ).then((_) {
      if (mounted) setState(() => _isPaused = false);
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, 'crossword');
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
    _gridSize = 7 + (widget.level ~/ 3);
    if (_gridSize > 12) _gridSize = 12;

    int wordCount = 3 + (widget.level ~/ 2);
    if (wordCount > 8) {
      wordCount = 8;
    }

    String category = _wordPool.keys.elementAt(_rng.nextInt(_wordPool.length));
    var pool = _wordPool[category]!;
    var selectedKeys = pool.keys.toList()..shuffle(_rng);
    var selectedWords = selectedKeys.take(wordCount).toList();

    _generateCrossword(selectedWords, pool);
    _sessionScore = 0;
    _multiplier = 1;
    _lives = 5;
    _celebrating = false;
    _selectedWordForSuggestions = null;
    _isPaused = false;
  }

  void _generateCrossword(List<String> words, Map<String, String> hints) {
    _grid = List.generate(_gridSize, (_) => List.generate(_gridSize, (_) => null));
    _words = [];

    String firstWord = words[0];
    int startIdx = (_gridSize - firstWord.length) ~/ 2;
    int midRow = _gridSize ~/ 2;
    List<_CrosswordCell> firstCells = [];
    for (int i = 0; i < firstWord.length; i++) {
       var cell = _CrosswordCell(startIdx + i, midRow, firstWord[i]);
       _grid[midRow][startIdx + i] = cell;
       firstCells.add(cell);
    }
    _words.add(_CrosswordWord(1, firstWord, hints[firstWord]!, firstCells, false));

    for (int i = 1; i < words.length; i++) {
      String word = words[i];
      bool placed = false;
      
      for (int r = 0; r < _gridSize && !placed; r++) {
        for (int c = 0; c < _gridSize && !placed; c++) {
          if (_grid[r][c] != null) {
            String existingChar = _grid[r][c]!.char;
            int charIdx = word.indexOf(existingChar);
            if (charIdx != -1) {
              if (_tryPlace(word, r - charIdx, c, true, hints[word]!, i + 1)) {
                placed = true;
              } else if (_tryPlace(word, r, c - charIdx, false, hints[word]!, i + 1)) {
                placed = true;
              }
            }
          }
        }
      }
      
      if (!placed) {
        int attempts = 0;
        while (!placed && attempts < 50) {
          attempts++;
          int rr = _rng.nextInt(_gridSize);
          int cc = _rng.nextInt(_gridSize);
          bool vert = _rng.nextBool();
          if (_tryPlace(word, rr, cc, vert, hints[word]!, i + 1)) {
            placed = true;
          }
        }
      }
    }
  }

  bool _tryPlace(String word, int r, int c, bool vertical, String hint, int num) {
    if (r < 0 || c < 0) return false;
    if (vertical && r + word.length > _gridSize) return false;
    if (!vertical && c + word.length > _gridSize) return false;

    List<_CrosswordCell> newCells = [];
    bool hasIntersection = false;

    for (int i = 0; i < word.length; i++) {
       int currR = vertical ? r + i : r;
       int currC = vertical ? c : c + i;
       
       var existing = _grid[currR][currC];
       if (existing != null) {
         if (existing.char != word[i]) return false;
         hasIntersection = true;
         newCells.add(existing);
       } else {
         if (vertical) {
           if (c > 0 && _grid[currR][c-1] != null) return false;
           if (c < _gridSize - 1 && _grid[currR][c+1] != null) return false;
         } else {
           if (r > 0 && _grid[r-1][currC] != null) return false;
           if (r < _gridSize - 1 && _grid[r+1][currC] != null) return false;
         }
         newCells.add(_CrosswordCell(currC, currR, word[i]));
       }
    }

    if (!hasIntersection && _words.isNotEmpty) return false;

    for (int i = 0; i < word.length; i++) {
       int currR = vertical ? r + i : r;
       int currC = vertical ? c : c + i;
       _grid[currR][currC] = newCells[i];
    }
    _words.add(_CrosswordWord(num, word, hint, newCells, vertical));
    return true;
  }

  void _onCellTap(int x, int y) {
    if (_celebrating || _isPaused) return;

    // Lógica de Varita Mágica
    final activePower = ref.read(activePowerUpProvider);
    if (activePower == 'wand') {
      var cell = _grid[y][x];
      if (cell != null && !cell.isFound) {
        _fillCell(cell);
        ref.read(profilesProvider.notifier).useItem(ref.read(activeProfileProvider)!.id, 'wand');
        ref.read(activePowerUpProvider.notifier).state = null;
        ref.read(sfxProvider.notifier).playIndependentSfx(AppAssets.sfxMagicWand);
        return;
      }
    }

    var cell = _grid[y][x];
    if (cell != null && !cell.isFound) {
      _showLetterSuggestions(cell);
    } else if (cell == null) {
      setState(() {
        _multiplier = 1;
        _deductLife();
      });
    }
  }

  void _deductLife() {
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
      _consecutiveErrors++;
      if (_lives > 0) _lives--;
      ref.read(gameStreakProvider.notifier).resetStreak();
    });
    if (_lives == 0) _handleGameOver();
  }

  void _showLetterSuggestions(_CrosswordCell cell) {
    const alphabet = 'ABCDEFGHIJKLMNÑOPQRSTUVWXYZ';
    List<String> options = [cell.char]; // 1 Correcta
    
    List<String> distractors = alphabet.split('').where((l) => l != cell.char).toList();
    distractors.shuffle(_rng);
    options.addAll(distractors.take(4)); // Añadir 4 incorrectas
    options.shuffle(_rng);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Qué letra va aquí?', textAlign: TextAlign.center),
        content: Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          children: options.map((letter) => GestureDetector(
            onTap: () {
              Navigator.pop(context);
              if (letter == cell.char) {
                _fillCell(cell);
              } else {
                setState(() {
                  _multiplier = 1;
                  _deductLife();
                });
              }
            },
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.purple),
              ),
              child: Center(child: Text(letter, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
            ),
          )).toList(),
        ),
      ),
    );
  }

  void _fillCell(_CrosswordCell cell) {
    SoundManager.playSuccess();
    ref.read(gameStreakProvider.notifier).addHit(context);
    setState(() {
      _consecutiveErrors = 0;
      cell.isFound = true;
      bool foundAnyNew = false;
      for (var w in _words) {
        if (!w.isFullyFound && w.cells.every((c) => c.isFound)) {
          w.isFullyFound = true;
          foundAnyNew = true;
          _sessionScore += (w.word.length * 10) * _multiplier;
          if (_selectedWordForSuggestions == w) {
            _selectedWordForSuggestions = null;
          }
        }
      }
      
      if (foundAnyNew) {
        if (_multiplier < 5) _multiplier++;
      } else {
        _sessionScore += 2 * _multiplier;
      }
    });

    if (_words.every((w) => w.isFullyFound)) {
      _onLevelComplete();
    }
  }

  void _addPointsToProfile() {
    final isMultiplayer = ref.read(isMultiplayerModeProvider);
    final profiles = ref.read(profilesProvider);
    if (!isMultiplayer) {
      final currentProfile = ref.read(activeProfileProvider);
      if (currentProfile != null) {
        ref.read(profilesProvider.notifier).updateScore(currentProfile.id, _sessionScore);
      }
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
      onRestartLevel: () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CrosswordScreen(level: widget.level)));
      },
      onRestartFromStart: () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CrosswordScreen(level: 1)));
      },
      onMenu: () => Navigator.pop(context),
    );
  }

  void _onLevelComplete() {
    setState(() => _celebrating = true);
    _addPointsToProfile();

    final activeProfile = ref.read(activeProfileProvider);
    if (activeProfile != null) {
      ref.read(profilesProvider.notifier).updateMaxLevel(activeProfile.id, 'crossword', widget.level + 1);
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
          onNextLevel: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CrosswordScreen(level: widget.level + 1))),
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
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CrosswordScreen(level: widget.level)));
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
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CrosswordScreen(level: widget.level + 1)));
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
          backgroundColor: Colors.purple.shade50,
          appBar: AppBar(
            title: Text(isMultiplayer ? 'Crucigrama – ${currentProfile?.name ?? ''}' : 'Crucigrama – Niv ${widget.level}'),
            backgroundColor: Colors.purple.shade600,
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
                  onPressed: _showCrosswordTip,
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
                    Expanded(child: _buildGrid()),
                    _buildWordOptionsPanel(),
                    _buildHints(),
                  ],
                ),
              ),
              PauseOverlay(
                isPaused: _isPaused,
                onResume: () => setState(() => _isPaused = false),
                onMenu: () => Navigator.pop(context),
              ),
              if (_errorCount > 0)
                FailureFlash(key: ValueKey('cross_fail_$_errorCount')),
              
              // Widget de Poderes Flotante
              const Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Center(child: PowerUpBar()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid() {
    return LayoutBuilder(builder: (context, constraints) {
      double minDim = min(constraints.maxWidth, constraints.maxHeight) - 20;
      double cellSize = minDim / _gridSize;

      return Center(
        child: Container(
          width: minDim,
          height: minDim,
          decoration: BoxDecoration(color: Colors.white.withAlpha(100), borderRadius: BorderRadius.circular(8)),
          child: Stack(
            children: [
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _gridSize),
                itemCount: _gridSize * _gridSize,
                itemBuilder: (context, index) {
                  int r = index ~/ _gridSize;
                  int c = index % _gridSize;
                  var cell = _grid[r][c];

                  if (cell == null) {
                    return GestureDetector(onTap: () => _onCellTap(c, r), child: Container(color: Colors.transparent));
                  }

                  var wordStarts = _words.where((w) => w.cells.first == cell).toList();

                  return GestureDetector(
                    onTap: () => _onCellTap(c, r),
                    child: Container(
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: cell.isFound ? Colors.purple.shade100 : (_tipCell == cell ? Colors.yellow.shade200 : Colors.white),
                        border: Border.all(
                          color: _tipCell == cell ? Colors.orange : Colors.purple.shade300, 
                          width: _tipCell == cell ? 3 : 1
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Stack(
                        children: [
                          if (wordStarts.isNotEmpty)
                            Positioned(
                              top: 2, left: 2,
                              child: Text('${wordStarts[0].number}${wordStarts[0].isVertical ? 'V' : 'H'}',
                                style: TextStyle(fontSize: cellSize * 0.2, color: Colors.purple.shade400, fontWeight: FontWeight.bold)),
                            ),
                          Center(
                            child: Text(cell.isFound ? cell.char : '',
                              style: TextStyle(fontSize: cellSize * 0.6, fontWeight: FontWeight.bold, color: Colors.purple.shade900)),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              ..._words.where((w) => !w.isFullyFound).map((w) {
                return Positioned(
                  top: w.cells[0].y * cellSize,
                  left: w.cells[0].x * cellSize,
                  width: w.isVertical ? cellSize : cellSize * w.word.length,
                  height: w.isVertical ? cellSize * w.word.length : cellSize,
                  child: DragTarget<String>(
                    onWillAcceptWithDetails: (details) => !_isPaused,
                    onAcceptWithDetails: (details) {
                      if (_isPaused) return;
                      if (details.data == w.word) {
                        setState(() => w.isCorrectFlash = true);
                        for (var cell in w.cells) {
                          _fillCell(cell);
                        }
                        Timer(const Duration(milliseconds: 1000), () {
                          if (mounted) setState(() => w.isCorrectFlash = false);
                        });
                      } else {
                        setState(() {
                          w.isIncorrectFlash = true;
                          _multiplier = 1;
                          _deductLife();
                        });
                        Timer(const Duration(milliseconds: 1000), () {
                          if (mounted) setState(() => w.isIncorrectFlash = false);
                        });
                      }
                    },
                    builder: (context, candidateData, rejectedData) {
                      bool isHovering = candidateData.isNotEmpty;
                      Color overlayColor = Colors.transparent;
                      if (w.isCorrectFlash) {
                        overlayColor = Colors.green.withValues(alpha: 0.4);
                      } else if (w.isIncorrectFlash) {
                        overlayColor = Colors.red.withValues(alpha: 0.4);
                      } else if (isHovering && !_isPaused) {
                        overlayColor = Colors.purple.withValues(alpha: 0.15);
                      }

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) {
                          int localX = (details.localPosition.dx / cellSize).floor();
                          int localY = (details.localPosition.dy / cellSize).floor();
                          _onCellTap(w.cells[0].x + localX, w.cells[0].y + localY);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: overlayColor,
                            border: (isHovering || w.isCorrectFlash || w.isIncorrectFlash) 
                                ? Border.all(
                                    color: w.isCorrectFlash ? Colors.green : (w.isIncorrectFlash ? Colors.red : Colors.purple.shade300), 
                                    width: 2) 
                                : null,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildHints() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _words.length,
        itemBuilder: (context, index) {
          final w = _words[index];
          bool isSelected = _selectedWordForSuggestions == w;
          return GestureDetector(
            onTap: () {
              if (!w.isFullyFound && !_isPaused) {
                setState(() => _selectedWordForSuggestions = isSelected ? null : w);
              }
            },
            child: Container(
              width: 150,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: w.isFullyFound ? Colors.green.shade100 : (isSelected ? Colors.purple.shade50 : Colors.white),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? Colors.purple : Colors.purple.shade200, width: isSelected ? 2 : 1),
                boxShadow: [if(!w.isFullyFound && !isSelected) const BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${w.number}. ${w.isVertical ? 'Vertical' : 'Horizontal'}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple)),
                  const Divider(height: 10),
                  Expanded(
                    child: Center(
                      child: Text(w.hint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12), maxLines: 3, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWordOptionsPanel() {
    if (_selectedWordForSuggestions == null) {
      return const SizedBox(height: 60, child: Center(child: Text('Toca una pista para ver opciones', style: TextStyle(color: Colors.grey, fontSize: 12))));
    }
    
    final word = _selectedWordForSuggestions!;
    List<String> choices = [word.word];
    var categoryKeys = _wordPool.keys.toList();
    while (choices.length < 3) {
      String cat = categoryKeys[_rng.nextInt(categoryKeys.length)];
      String distract = _wordPool[cat]!.keys.elementAt(_rng.nextInt(_wordPool[cat]!.length));
      if (!choices.contains(distract)) choices.add(distract);
    }
    choices.shuffle(_rng);

    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 5,
        children: choices.map((choice) => Draggable<String>(
          data: choice,
          feedback: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: Colors.purple, borderRadius: BorderRadius.circular(12)),
              child: Text(choice, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: Chip(label: Text(choice))),
          child: Chip(
            backgroundColor: Colors.purple.shade100,
            side: const BorderSide(color: Colors.purple),
            label: Text(choice, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        )).toList(),
      ),
    );
  }
  void _showCrosswordTip() {
    if (_isPaused || _celebrating) return;

    // Find a word that is not fully found
    List<_CrosswordWord> unfoundWords = _words.where((w) => !w.isFullyFound).toList();
    if (unfoundWords.isEmpty) return;

    // Pick the first word (or a random one)
    _CrosswordWord targetWord = unfoundWords[0];
    
    // Find an empty cell in that word
    List<_CrosswordCell> emptyCells = targetWord.cells.where((c) => !c.isFound).toList();
    if (emptyCells.isEmpty) return;

    _CrosswordCell targetCell = emptyCells[_rng.nextInt(emptyCells.length)];

    setState(() {
      _tipCell = targetCell;
    });

    GameNotification.showTip(
      context: context,
      tip: "¡Mira con atención! Esta letra '${targetCell.char}' va aquí."
    );

    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted) setState(() => _tipCell = null);
    });
  }
}
