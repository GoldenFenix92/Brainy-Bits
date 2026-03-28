import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'alphabet_game_screen.dart';

/// Section 1 – Theory: large letter + examples grid
class VowelTheorySection extends StatefulWidget {
  final String letter;
  final VowelData vowel;
  final VoidCallback onComplete;
  final VoidCallback onNext;
  final bool isCompleted;

  const VowelTheorySection({
    super.key,
    required this.letter,
    required this.vowel,
    required this.onComplete,
    required this.onNext,
    required this.isCompleted,
  });

  @override
  State<VowelTheorySection> createState() => _VowelTheorySectionState();
}

class _VowelTheorySectionState extends State<VowelTheorySection>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  final Set<int> _revealedIndices = {};
  bool _allRevealed = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.06)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _onExampleTap(int index) {
    if (!_revealedIndices.contains(index)) {
      setState(() {
        _revealedIndices.add(index);
        if (_revealedIndices.length >= widget.vowel.examples.length) {
          _allRevealed = true;
          if (!widget.isCompleted) widget.onComplete();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.vowel;
    final examples = v.examples;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        children: [
          // ── BIG letter ─────────────────────────────────────────────────
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [v.colorLight, v.color.withAlpha(60)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: v.color.withAlpha(80),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.letter,
                  style: TextStyle(
                    fontSize: 110,
                    fontWeight: FontWeight.w900,
                    color: v.color,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Sound hint ─────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: v.color.withAlpha(30),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: v.color.withAlpha(80)),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: v.sound.split('||').map((part) {
                if (part.startsWith('assets/') && part.endsWith('.svg')) {
                  return SvgPicture.asset(
                    part,
                    width: 24,
                    height: 24,
                  );
                }
                return Text(
                  part,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: v.color.withAlpha(230),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // ── Instruction ────────────────────────────────────────────────
          const Text(
            '¡Toca cada imagen para descubrir qué empieza con esta letra!',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          const SizedBox(height: 16),

          // ── Examples grid ──────────────────────────────────────────────
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.0,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: examples.length,
            itemBuilder: (_, i) {
              final revealed = _revealedIndices.contains(i);
              return GestureDetector(
                onTap: revealed ? null : () => _onExampleTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: revealed ? Colors.white : v.color.withAlpha(30),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: revealed ? v.color : v.color.withAlpha(60),
                      width: revealed ? 2.5 : 1.5,
                    ),
                    boxShadow: revealed
                        ? [
                            BoxShadow(
                              color: v.color.withAlpha(60),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : [],
                  ),
                  child: revealed
                      ? _RevealedCard(example: examples[i], color: v.color)
                      : _HiddenCard(letter: widget.letter, color: v.color),
                ),
              );
            },
          ),
          const SizedBox(height: 28),

          // ── Next button ────────────────────────────────────────────────
          AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: _allRevealed ? 1.0 : 0.35,
            child: ElevatedButton.icon(
              onPressed: _allRevealed ? widget.onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: v.color,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: _allRevealed ? 6 : 0,
              ),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text(
                '¡Siguiente: Trazado!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (!_allRevealed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Toca todas las imágenes para continuar',
                style:
                    TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
        ],
      ),
    );
  }
}

class _RevealedCard extends StatelessWidget {
  final VowelAssetExample example;
  final Color color;
  const _RevealedCard({required this.example, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(example.assetPath, width: 72, height: 72),
        const SizedBox(height: 8),
        Text(
          example.label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _HiddenCard extends StatelessWidget {
  final String letter;
  final Color color;
  const _HiddenCard({required this.letter, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.touch_app_rounded, size: 40, color: color.withAlpha(120)),
        const SizedBox(height: 8),
        Text(
          '¡Tócame!',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color.withAlpha(160),
          ),
        ),
      ],
    );
  }
}
