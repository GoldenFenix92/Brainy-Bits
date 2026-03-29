import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../widgets/failure_flash.dart';
import 'alphabet_game_screen.dart';
import '../../utils/app_assets.dart';

/// Section 4 – Drag the letter: silhouetted images, drag the letter badge
/// onto the image that begins with it.
class VowelDragSection extends StatefulWidget {
  final String letter;
  final VowelData vowel;
  final VoidCallback onComplete;
  final VoidCallback onNext;
  final VoidCallback? onError;
  final bool isCompleted;

  const VowelDragSection({
    super.key,
    required this.letter,
    required this.vowel,
    required this.onComplete,
    required this.onNext,
    this.onError,
    required this.isCompleted,
  });

  @override
  State<VowelDragSection> createState() => _VowelDragSectionState();
}

// Wrong-start assets (distractors) – things that don't start with the vowel
const List<String> _kDistractorAssets = [
  AppAssets.animalCat,
  AppAssets.animalDog,
  AppAssets.foodPizza,
  AppAssets.objGuitar,
  AppAssets.animalMonkey,
  AppAssets.objRocket,
  AppAssets.animalTiger,
  AppAssets.foodBurger,
  AppAssets.animalButterfly,
  AppAssets.objTrain,
  AppAssets.animalSnake,
  AppAssets.foodDonut,
];

class _VowelDragSectionState extends State<VowelDragSection> {
  final Random _rng = Random();
  late List<_ImageSlot> _slots;
  int _correctFoundCount = 0;
  int _totalCorrect = 0;
  int _wrongDropCount = 0;
  bool _done = false;
  String? _feedback; // 'correct' | 'wrong'

  @override
  void initState() {
    super.initState();
    _buildSlots();
  }

  void _buildSlots() {
    final correctExamples = List.of(widget.vowel.examples)..shuffle(_rng);
    final correctPick = correctExamples.take(3).toList(); // 3 correct
    _totalCorrect = correctPick.length;

    final distractors = List.of(_kDistractorAssets)
      ..removeWhere((d) => correctExamples.any((e) => e.assetPath == d))
      ..shuffle(_rng);
    final distractorPick = distractors.take(2).toList(); // 2 wrong

    _slots = [
      ...correctPick.map((e) => _ImageSlot(
            assetPath: e.assetPath,
            label: e.label,
            isCorrect: true,
          )),
      ...distractorPick.map((path) => _ImageSlot(
            assetPath: path,
            label: '',
            isCorrect: false,
          )),
    ]..shuffle(_rng);
  }

  void _onDrop(_ImageSlot slot) {
    if (_done || slot.found) return;
    setState(() {
      if (slot.isCorrect) {
        slot.found = true;
        _correctFoundCount++;
        _feedback = 'correct';
        if (_correctFoundCount >= _totalCorrect) {
          _done = true;
          if (!widget.isCompleted) widget.onComplete();
        }
      } else {
        _feedback = 'wrong';
        _wrongDropCount++;
        if (widget.onError != null) widget.onError!();
      }
    });
    Future.delayed(const Duration(milliseconds: 700),
        () { if (mounted) setState(() => _feedback = null); });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
        // header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Column(
            children: [
              Text(
                'Arrastra la "${widget.letter}" a la imagen correcta',
                style: const TextStyle(
                    fontSize: 19, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'Encuentra las imágenes que empiezan con "${widget.letter}"',
                style:
                    TextStyle(fontSize: 13, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        // Draggable letter badge
        const SizedBox(height: 10),
        Draggable<String>(
          data: widget.letter,
          feedback: Material(
            color: Colors.transparent,
            child: _LetterBadge(
              letter: widget.letter,
              color: widget.vowel.color,
              size: 72,
            ),
          ),
          childWhenDragging: Opacity(
            opacity: 0.35,
            child: _LetterBadge(
              letter: widget.letter,
              color: widget.vowel.color,
              size: 72,
            ),
          ),
          child: _LetterBadge(
            letter: widget.letter,
            color: widget.vowel.color,
            size: 72,
          ),
        ),
        const SizedBox(height: 6),
        Text('⬆ Arrástrame',
            style: TextStyle(
                fontSize: 12,
                color: widget.vowel.color,
                fontWeight: FontWeight.w600)),

        const SizedBox(height: 14),

        // feedback banner
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _feedback == null
              ? const SizedBox(height: 30)
              : Container(
                  key: ValueKey(_feedback),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 6),
                  decoration: BoxDecoration(
                    color: _feedback == 'correct'
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _feedback == 'correct'
                        ? '¡Correcto! 🎉'
                        : '¡Eso no empieza con "${widget.letter}"! Intenta otra',
                    style: TextStyle(
                      color: _feedback == 'correct'
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
        ),

        const SizedBox(height: 8),

        // image slots grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.9,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _slots.length,
            itemBuilder: (_, i) {
              final slot = _slots[i];
              return DragTarget<String>(
                onWillAcceptWithDetails: (d) => !slot.found,
                onAcceptWithDetails: (_) => _onDrop(slot),
                builder: (_, cand, __) {
                  final isHovering = cand.isNotEmpty;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    decoration: BoxDecoration(
                      color: slot.found
                          ? Colors.green.shade100
                          : isHovering
                              ? widget.vowel.color.withAlpha(40)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: slot.found
                            ? Colors.green.shade400
                            : isHovering
                                ? widget.vowel.color
                                : Colors.grey.shade300,
                        width: slot.found || isHovering ? 2.5 : 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(15),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Image: silhouette until found
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            ColorFiltered(
                              colorFilter: slot.found
                                  ? const ColorFilter.mode(
                                      Colors.transparent,
                                      BlendMode.multiply)
                                  : const ColorFilter.matrix([
                                      0, 0, 0, 0, 0,
                                      0, 0, 0, 0, 0,
                                      0, 0, 0, 0, 0,
                                      0, 0, 0, 1, 0,
                                    ]),
                              child: SvgPicture.asset(
                                slot.assetPath,
                                width: 55,
                                height: 55,
                              ),
                            ),
                            if (slot.found)
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade400,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check,
                                      size: 14, color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          slot.found ? slot.label : '???',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: slot.found
                                ? Colors.green.shade700
                                : Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),

        // next button
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: AnimatedOpacity(
            opacity: _done ? 1.0 : 0.35,
            duration: const Duration(milliseconds: 400),
            child: ElevatedButton.icon(
              onPressed: _done ? widget.onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.vowel.color,
                foregroundColor: Colors.white,
                minimumSize:
                    const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text(
                '¡Siguiente: Dibuja en Arena!',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Arrastra la letra a todas las imágenes correctas',
              style:
                  TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
          ],
        ),
        if (_feedback == 'wrong')
          FailureFlash(key: ValueKey('drag_fail_$_wrongDropCount')),
      ],
    );
  }
}

class _ImageSlot {
  final String assetPath;
  final String label;
  final bool isCorrect;
  bool found = false;

  _ImageSlot(
      {required this.assetPath,
      required this.label,
      required this.isCorrect});
}

class _LetterBadge extends StatelessWidget {
  final String letter;
  final Color color;
  final double size;

  const _LetterBadge(
      {required this.letter, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [color.withAlpha(200), color],
          center: const Alignment(-0.3, -0.3),
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: color.withAlpha(120),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Center(
        child: Text(
          letter,
          style: const TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
