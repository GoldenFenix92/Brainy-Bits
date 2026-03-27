import 'dart:math';
import 'package:flutter/material.dart';
import '../../widgets/failure_flash.dart';
import 'alphabet_game_screen.dart';

/// Section 2 – Letter Tracing:
/// Shows the letter silhouette in the background, arrow guides overlaid.
/// User must tap each arrow (step) in order to "complete" the trace.
class VowelTracingSection extends StatefulWidget {
  final String letter;
  final VowelData vowel;
  final VoidCallback onComplete;
  final VoidCallback onNext;
  final bool isCompleted;

  const VowelTracingSection({
    super.key,
    required this.letter,
    required this.vowel,
    required this.onComplete,
    required this.onNext,
    required this.isCompleted,
  });

  @override
  State<VowelTracingSection> createState() => _VowelTracingSectionState();
}

// A tracing "step": an arrow drawn at a position on the letter
class _TraceStep {
  final Offset start;
  final Offset end;
  final String hint;

  const _TraceStep(this.start, this.end, this.hint);
}

// Per-letter stroke guides (normalized 0-1 coords for a 300x300 canvas)
// Tuned to stay strictly inside the silhouette of the letter.
const Map<String, List<_TraceStep>> _traceSteps = {
  'A': [
    _TraceStep(Offset(0.5, 0.15), Offset(0.2, 0.85), '1  Baja desde el centro'),
    _TraceStep(
        Offset(0.5, 0.15), Offset(0.8, 0.85), '2  Baja hacia la derecha'),
    _TraceStep(Offset(0.3, 0.55), Offset(0.7, 0.55), '3  Línea del medio'),
  ],
  'a': [
    _TraceStep(
        Offset(0.65, 0.35), Offset(0.35, 0.35), '1  Curva superior izquierda'),
    _TraceStep(
        Offset(0.35, 0.35), Offset(0.35, 0.7), '2  Baja por la izquierda'),
    _TraceStep(Offset(0.65, 0.35), Offset(0.65, 0.8), '3  Baja por la derecha'),
  ],
  'E': [
    _TraceStep(
        Offset(0.25, 0.15), Offset(0.25, 0.85), '1  Línea vertical izquierda'),
    _TraceStep(Offset(0.25, 0.15), Offset(0.75, 0.15), '2  Línea superior'),
    _TraceStep(Offset(0.25, 0.5), Offset(0.65, 0.5), '3  Línea del medio'),
    _TraceStep(Offset(0.25, 0.85), Offset(0.75, 0.85), '4  Línea inferior'),
  ],
  'e': [
    _TraceStep(Offset(0.25, 0.5), Offset(0.75, 0.5), '1  Línea central →'),
    _TraceStep(Offset(0.75, 0.5), Offset(0.75, 0.35), '2  Curva superior'),
    _TraceStep(Offset(0.75, 0.35), Offset(0.25, 0.35), '3  Curva izquierda'),
    _TraceStep(Offset(0.25, 0.35), Offset(0.25, 0.7), '4  Baja a la izquierda'),
    _TraceStep(Offset(0.25, 0.7), Offset(0.7, 0.85), '5  Curva inferior'),
  ],
  'I': [
    _TraceStep(Offset(0.35, 0.15), Offset(0.65, 0.15), '1  Línea superior'),
    _TraceStep(
        Offset(0.5, 0.15), Offset(0.5, 0.85), '2  Línea vertical central'),
    _TraceStep(Offset(0.35, 0.85), Offset(0.65, 0.85), '3  Línea inferior'),
  ],
  'i': [
    _TraceStep(Offset(0.5, 0.4), Offset(0.5, 0.85), '1  Línea vertical'),
    _TraceStep(Offset(0.5, 0.18), Offset(0.5, 0.18), '2  ¡El punto arriba!'),
  ],
  'O': [
    _TraceStep(
        Offset(0.5, 0.15), Offset(0.15, 0.5), '1  Curva izquierda superior'),
    _TraceStep(
        Offset(0.15, 0.5), Offset(0.5, 0.85), '2  Curva izquierda inferior'),
    _TraceStep(
        Offset(0.5, 0.85), Offset(0.85, 0.5), '3  Curva derecha inferior'),
    _TraceStep(
        Offset(0.85, 0.5), Offset(0.5, 0.15), '4  Curva derecha superior'),
  ],
  'o': [
    _TraceStep(
        Offset(0.5, 0.3), Offset(0.25, 0.55), '1  Curva superior izquierda'),
    _TraceStep(
        Offset(0.25, 0.55), Offset(0.5, 0.8), '2  Curva inferior izquierda'),
    _TraceStep(
        Offset(0.5, 0.8), Offset(0.75, 0.55), '3  Curva inferior derecha'),
    _TraceStep(
        Offset(0.75, 0.55), Offset(0.5, 0.3), '4  Curva superior derecha'),
  ],
  'U': [
    _TraceStep(
        Offset(0.25, 0.15), Offset(0.25, 0.65), '1  Baja por la izquierda'),
    _TraceStep(
        Offset(0.25, 0.65), Offset(0.5, 0.85), '2  Curva inferior izquierda'),
    _TraceStep(
        Offset(0.5, 0.85), Offset(0.75, 0.65), '3  Curva inferior derecha'),
    _TraceStep(
        Offset(0.75, 0.65), Offset(0.75, 0.15), '4  Sube por la derecha'),
  ],
  'u': [
    _TraceStep(
        Offset(0.25, 0.3), Offset(0.25, 0.65), '1  Baja por la izquierda'),
    _TraceStep(Offset(0.25, 0.65), Offset(0.5, 0.85), '2  Curva inferior'),
    _TraceStep(
        Offset(0.5, 0.85), Offset(0.75, 0.65), '3  Curva inferior derecha'),
    _TraceStep(Offset(0.75, 0.65), Offset(0.75, 0.3), '4  Sube y termina'),
  ],
};

class _VowelTracingSectionState extends State<VowelTracingSection>
    with TickerProviderStateMixin {
  int _activeStep = 0;
  bool _done = false;
  int _errorCount = 0;
  late List<_TraceStep> _steps;
  late AnimationController _arrowBounce;
  late Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _steps = _traceSteps[widget.letter] ??
        [
          const _TraceStep(Offset(0.2, 0.1), Offset(0.8, 0.9), 'Traza la letra')
        ];
    _arrowBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _bounce = Tween<double>(begin: 0, end: 8).animate(
        CurvedAnimation(parent: _arrowBounce, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _arrowBounce.dispose();
    super.dispose();
  }

  void _onDrag(Offset localPos) {
    if (_done) return;

    final active = _steps[_activeStep];
    const w = 300.0;
    const h = 300.0;

    // Convert normalized coordinates to actual canvas coordinates
    final start = Offset(active.start.dx * w, active.start.dy * h);
    final end = Offset(active.end.dx * w, active.end.dy * h);

    // Check if the current point is a dot (start == end)
    if ((start - end).distance < 1.0) {
      if ((localPos - start).distance < 45.0) {
        _advanceStep();
      }
      return;
    }

    // For lines: Calculate the distance from localPos to the line segment
    final l2 = (end - start).distanceSquared;
    double t = 0.0;
    if (l2 > 0.0) {
      t = max(
          0,
          min(
              1,
              (localPos - start).dy * (end - start).dy / l2 +
                  (localPos - start).dx * (end - start).dx / l2));
    }
    final projection = start + (end - start) * t;
    final distanceToLine = (localPos - projection).distance;

    // If the trace is close enough to the line, complete the step
    if (distanceToLine < 45.0) {
      _advanceStep();
    } else {
      // Wrong touch
      setState(() {
        _errorCount++;
      });
    }
  }

  void _advanceStep() {
    setState(() {
      _activeStep++;
      if (_activeStep >= _steps.length) {
        _done = true;
        if (!widget.isCompleted) widget.onComplete();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        children: [
          Text(
            'Aprende a trazar la "${widget.letter}"',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _done
                ? '¡Perfecto! Trazaste la letra correctamente'
                : 'Sigue las flechas en orden. ¡Toca cada flecha!',
            style: TextStyle(
              fontSize: 14,
              color: _done ? Colors.green.shade700 : Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // ── Canvas area ────────────────────────────────────────────────
          Center(
            child: SizedBox(
              width: 300,
              height: 300,
              child: GestureDetector(
                onPanDown: (details) => _onDrag(details.localPosition),
                onPanUpdate: (details) => _onDrag(details.localPosition),
                child: CustomPaint(
                  painter: _TracingPainter(
                    letter: widget.letter,
                    steps: _steps,
                    activeStep: _activeStep,
                    color: widget.vowel.color,
                    bounceOffset: _bounce.value,
                  ),
                  child: AnimatedBuilder(
                    animation: _bounce,
                    builder: (_, __) => CustomPaint(
                      painter: _TracingPainter(
                        letter: widget.letter,
                        steps: _steps,
                        activeStep: _activeStep,
                        color: widget.vowel.color,
                        bounceOffset: _bounce.value,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Step hint ──────────────────────────────────────────────────
          if (!_done && _activeStep < _steps.length)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: widget.vowel.color.withAlpha(30),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app, color: widget.vowel.color),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _steps[_activeStep].hint,
                      style: TextStyle(
                          color: widget.vowel.color,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

          // ── Step counter ───────────────────────────────────────────────
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_steps.length, (i) {
              return Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _activeStep
                      ? Colors.green.shade400
                      : (i == _activeStep
                          ? widget.vowel.color
                          : Colors.grey.shade300),
                ),
                child: Center(
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 28),
          AnimatedOpacity(
            opacity: _done ? 1.0 : 0.35,
            duration: const Duration(milliseconds: 400),
            child: ElevatedButton.icon(
              onPressed: _done ? widget.onNext : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.vowel.color,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text(
                '¡Siguiente: Caza Globos!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (!_done)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Completa el trazado para continuar',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
        ],
      ),
    ),
        if (_errorCount > 0)
          FailureFlash(key: ValueKey('trace_fail_$_errorCount')),
      ],
    );
  }
}

// ─── CustomPainter for tracing ────────────────────────────────────────────
class _TracingPainter extends CustomPainter {
  final String letter;
  final List<_TraceStep> steps;
  final int activeStep;
  final Color color;
  final double bounceOffset;

  _TracingPainter({
    required this.letter,
    required this.steps,
    required this.activeStep,
    required this.color,
    required this.bounceOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ── Letter silhouette background ──────────────────────────────────
    final bgPaint = Paint()
      ..color = color.withAlpha(18)
      ..style = PaintingStyle.fill;
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      const Radius.circular(20),
    );
    canvas.drawRRect(bgRect, bgPaint);

    // Letter text silhouette
    final tp = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: h * 0.88,
          fontWeight: FontWeight.w900,
          color: color.withAlpha(40),
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
        canvas, Offset((w - tp.width) / 2, (h - tp.height) / 2 + h * 0.02));

    // ── Completed steps ───────────────────────────────────────────────
    final donePaint = Paint()
      ..color = Colors.green.shade400
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < activeStep && i < steps.length; i++) {
      final s = steps[i];
      _drawArrow(canvas, Offset(s.start.dx * w, s.start.dy * h),
          Offset(s.end.dx * w, s.end.dy * h), donePaint, size);
    }

    // ── Active step arrow (bouncing) ──────────────────────────────────
    if (activeStep < steps.length) {
      final step = steps[activeStep];
      final activePaint = Paint()
        ..color = color
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      // compute direction for bounce
      final dx = step.end.dx - step.start.dx;
      final dy = step.end.dy - step.start.dy;
      final len = sqrt(dx * dx + dy * dy);
      final perpendicular = len > 0 ? Offset(-dy / len, dx / len) : Offset.zero;
      final bo = perpendicular * bounceOffset;

      _drawArrow(
        canvas,
        Offset(step.start.dx * w + bo.dx, step.start.dy * h + bo.dy),
        Offset(step.end.dx * w + bo.dx, step.end.dy * h + bo.dy),
        activePaint,
        size,
      );
    }
  }

  void _drawArrow(Canvas c, Offset from, Offset to, Paint p, Size size) {
    c.drawLine(from, to, p);
    // Arrow head
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final len = sqrt(dx * dx + dy * dy);
    if (len == 0) return;
    final ux = dx / len;
    final uy = dy / len;
    const arrowLen = 14.0;
    const arrowAngle = 0.4;
    final p1 = Offset(
        to.dx - arrowLen * (ux * cos(arrowAngle) - uy * sin(arrowAngle)),
        to.dy - arrowLen * (uy * cos(arrowAngle) + ux * sin(arrowAngle)));
    final p2 = Offset(
        to.dx - arrowLen * (ux * cos(-arrowAngle) - uy * sin(-arrowAngle)),
        to.dy - arrowLen * (uy * cos(-arrowAngle) + ux * sin(-arrowAngle)));
    c.drawLine(to, p1, p);
    c.drawLine(to, p2, p);
  }

  @override
  bool shouldRepaint(_TracingPainter old) =>
      old.activeStep != activeStep || old.bounceOffset != bounceOffset;
}
