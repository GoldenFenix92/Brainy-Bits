import 'package:brainybits/utils/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'alphabet_game_screen.dart';
import 'vowel_section_theory.dart';
import 'vowel_section_tracing.dart';
import 'vowel_section_balloon.dart';
import 'vowel_section_drag.dart';
import 'vowel_section_sand.dart';
import '../../widgets/game_notification.dart';

/// Orchestrates all 5 sections for one vowel, first uppercase then lowercase.
class VowelJourneyScreen extends StatefulWidget {
  final VowelData vowel;
  const VowelJourneyScreen({super.key, required this.vowel});

  @override
  State<VowelJourneyScreen> createState() => _VowelJourneyScreenState();
}

enum _JourneyPhase { uppercase, lowercase }

class _VowelJourneyScreenState extends State<VowelJourneyScreen> {
  final PageController _pageCtrl = PageController();
  _JourneyPhase _phase = _JourneyPhase.uppercase;
  // 5 sections per case
  static const int _sectionsPerCase = 5;
  int _currentSection = 0; // 0-4 for upper, then 0-4 for lower
  int _consecutiveErrors = 0;

  // Which sections are completed (10 total)
  final List<bool> _completedUpper = List.filled(5, false);
  final List<bool> _completedLower = List.filled(5, false);

  bool get _isUppercase => _phase == _JourneyPhase.uppercase;
  String get _currentLetter =>
      _isUppercase ? widget.vowel.letter : widget.vowel.letter.toLowerCase();
  List<bool> get _completedList =>
      _isUppercase ? _completedUpper : _completedLower;

  void _onSectionComplete(int sectionIndex) {
    setState(() {
      _completedList[sectionIndex] = true;
      _consecutiveErrors = 0;
    });
  }

  void _onError() {
    setState(() {
      _consecutiveErrors++;
    });
  }

  void _goToNext() {
    if (_currentSection < _sectionsPerCase - 1) {
      setState(() => _currentSection++);
      _pageCtrl.animateToPage(
        _currentSection,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // Finished all sections for current case
      if (_phase == _JourneyPhase.uppercase) {
        _showCaseCompleteDialog(isUppercase: true);
      } else {
        _showAllDoneDialog();
      }
    }
  }

  void _switchToLowercase() {
    setState(() {
      _phase = _JourneyPhase.lowercase;
      _currentSection = 0;
    });
    _pageCtrl.jumpToPage(0);
  }

  void _showCaseCompleteDialog({required bool isUppercase}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: widget.vowel.colorLight,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('¡Genial!'),
            const SizedBox(width: 8),
            SvgPicture.asset(AppAssets.uiGlowStar, width: 32, height: 32),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Aprendiste la "${widget.vowel.letter}" MAYÚSCULA',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 12),
            Text(
              'Ahora aprenderemos la "${widget.vowel.letter.toLowerCase()}" minúscula',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: Colors.black54),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.vowel.color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(context);
              _switchToLowercase();
            },
            child: const Text(
              '¡Vamos! →',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  void _showAllDoneDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: widget.vowel.colorLight,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('¡Lo lograste!'),
            const SizedBox(width: 8),
            SvgPicture.asset(AppAssets.uiGlowStar, width: 32, height: 32),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Ya conoces la vocal\n"${widget.vowel.letter}" en mayúscula y minúscula',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            Column(
              children: [
                const SizedBox(height: 10),
                SvgPicture.asset(
                  AppAssets.uiVictoryTrophy,
                  width: 120, 
                  height: 120,
                ),
                const SizedBox(height: 16),
                Text(
                  '¡Eres un campeón de las vocales!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: widget.vowel.color),
                ),
              ],
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.vowel.color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            onPressed: () {
              Navigator.of(context)
                ..pop() // dialog
                ..pop(); // journey screen → vowel selector
            },
            child: const Text(
              'Volver al inicio',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // Build one section widget for current letter case
  Widget _buildSection(int index, String letter) {
    void onComplete() => _onSectionComplete(index);
    final onNext = _goToNext;
    final onError = _onError;
    final isCompleted = _completedList[index];
    final v = widget.vowel;

    switch (index) {
      case 0:
        return VowelTheorySection(
          letter: letter,
          vowel: v,
          onComplete: onComplete,
          onNext: onNext,
          isCompleted: isCompleted,
        );
      case 1:
        return VowelTracingSection(
          letter: letter,
          vowel: v,
          onComplete: onComplete,
          onNext: onNext,
          onError: onError,
          isCompleted: isCompleted,
        );
      case 2:
        return VowelBalloonSection(
          letter: letter,
          vowel: v,
          onComplete: onComplete,
          onNext: onNext,
          onError: onError,
          isCompleted: isCompleted,
        );
      case 3:
        return VowelDragSection(
          letter: letter,
          vowel: v,
          onComplete: onComplete,
          onNext: onNext,
          onError: onError,
          isCompleted: isCompleted,
        );
      case 4:
        return VowelSandSection(
          letter: letter,
          vowel: v,
          onComplete: onComplete,
          onNext: onNext,
          onError: onError,
          isCompleted: isCompleted,
        );
      default:
        return const SizedBox();
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _showVowelTip() {
    // We will implement section-specific tips if needed, 
    // but for now we provide a general context-aware tip via GameNotification.
    String tipText = "";
    switch (_currentSection) {
      case 0: tipText = "¡Mira bien cómo se forma la letra!"; break;
      case 1: tipText = "Sigue la línea punteada con tu dedo sin soltarlo."; break;
      case 2: tipText = "Busca los globos que tienen la misma letra que ves arriba."; break;
      case 3: tipText = "Lleva los objetos que empiezan con esta vocal a su canasta."; break;
      case 4: tipText = "Dibuja la forma de la letra en la arena."; break;
    }

    GameNotification.showTip(
      context: context,
      tip: tipText
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('¿Salir del aprendizaje?'),
            content: const Text('Tu progreso en esta actividad se perderá.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Continuar aprendiendo'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(context, true),
                child:
                    const Text('Salir', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
        if ((leave ?? false) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: widget.vowel.colorLight,
        appBar: AppBar(
          backgroundColor: widget.vowel.color,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Vocal  ',
                  style: TextStyle(fontSize: 16),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(60),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _currentLetter,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _isUppercase ? 'MAYÚSCULA' : 'minúscula',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            if (_consecutiveErrors >= 2)
              IconButton(
                icon: SvgPicture.asset(AppAssets.objLightbulb, width: 28, height: 28),
                onPressed: _showVowelTip,
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            // ── Progress dots ──────────────────────────────────────────────
            _ProgressDots(
              total: _sectionsPerCase,
              current: _currentSection,
              completed: _completedList,
              color: widget.vowel.color,
            ),
            // ── Sections via PageView (swipe disabled; only Next btn) ──────
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _sectionsPerCase,
                itemBuilder: (_, i) => _buildSection(i, _currentLetter),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Progress dots ─────────────────────────────────────────────────────────
class _ProgressDots extends StatelessWidget {
  final int total;
  final int current;
  final List<bool> completed;
  final Color color;

  const _ProgressDots({
    required this.total,
    required this.current,
    required this.completed,
    required this.color,
  });

  static const List<String> _labels = [
    'Teoría',
    'Trazado',
    'Globos',
    'Arrastra',
    'Arena'
  ];
  static const List<IconData> _icons = [
    Icons.auto_stories,
    Icons.gesture,
    Icons.sports_soccer_outlined,
    Icons.touch_app,
    Icons.beach_access,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color.withAlpha(20),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(total, (i) {
          final isCurrent = i == current;
          final isDone = completed[i];
          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: isCurrent ? 36 : 28,
                  height: isCurrent ? 36 : 28,
                  decoration: BoxDecoration(
                    color: isDone
                        ? Colors.green.shade400
                        : isCurrent
                            ? color
                            : Colors.grey.shade300,
                    shape: BoxShape.circle,
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: color.withAlpha(120),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : [],
                  ),
                  child: Icon(
                    isDone ? Icons.check : _icons[i],
                    size: isCurrent ? 20 : 15,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _labels[i],
                    style: TextStyle(
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      color: isCurrent ? color : Colors.grey.shade500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
