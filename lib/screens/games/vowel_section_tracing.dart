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

// A tracing "step": a path stroke defining the skeleton of the letter
class _TraceStep {
  final Path path;
  final String hint;

  _TraceStep(this.path, this.hint);
}

Path _buildPath(void Function(Path) builder) {
  final p = Path();
  builder(p);
  return p;
}

// Per-letter stroke paths (normalized 0-1 coords for a 300x300 canvas)
// Tuned to stay strictly inside the silhouette of the letter.
final Map<String, List<_TraceStep>> _traceSteps = {
  'A': [
    _TraceStep(
        _buildPath((p) => p..moveTo(0.5, 0.15)..lineTo(0.18, 0.85)), '1  Baja por la izquierda'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.5, 0.15)..lineTo(0.82, 0.85)), '2  Baja por la derecha'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.3, 0.60)..lineTo(0.7, 0.60)), '3  Línea del medio'),
  ],
  'a': [
    _TraceStep(
        _buildPath((p) => p
          ..moveTo(0.75, 0.40)
          ..arcToPoint(const Offset(0.35, 0.40), radius: const Radius.circular(0.25), clockwise: false)
          ..arcToPoint(const Offset(0.35, 0.75), radius: const Radius.circular(0.25), clockwise: false)
          ..arcToPoint(const Offset(0.75, 0.75), radius: const Radius.circular(0.25), clockwise: false)),
        '1  El círculo'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.75, 0.30)..lineTo(0.75, 0.85)), '2  Baja por la derecha'),
  ],
  'E': [
    _TraceStep(
        _buildPath((p) => p..moveTo(0.25, 0.15)..lineTo(0.25, 0.85)), '1  Línea vertical'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.25, 0.15)..lineTo(0.75, 0.15)), '2  Línea superior'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.25, 0.50)..lineTo(0.65, 0.50)), '3  Línea del medio'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.25, 0.85)..lineTo(0.75, 0.85)), '4  Línea inferior'),
  ],
  'e': [
    _TraceStep(
        _buildPath((p) => p
          ..moveTo(0.3, 0.55)
          ..lineTo(0.7, 0.55)
          ..arcToPoint(const Offset(0.5, 0.35), radius: const Radius.circular(0.22), clockwise: false)
          ..arcToPoint(const Offset(0.3, 0.55), radius: const Radius.circular(0.22), clockwise: false)
          ..arcToPoint(const Offset(0.7, 0.82), radius: const Radius.circular(0.22), clockwise: false)),
        '1  Del centro y gira'),
  ],
  'I': [
    _TraceStep(
        _buildPath((p) => p..moveTo(0.35, 0.15)..lineTo(0.65, 0.15)), '1  Línea superior'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.5, 0.15)..lineTo(0.5, 0.85)), '2  Línea vertical'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.35, 0.85)..lineTo(0.65, 0.85)), '3  Línea inferior'),
  ],
  'i': [
    _TraceStep(
        _buildPath((p) => p..moveTo(0.5, 0.40)..lineTo(0.5, 0.85)), '1  Línea vertical'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.5, 0.18)..lineTo(0.5, 0.22)), '2  ¡El punto arriba!'),
  ],
  'O': [
    _TraceStep(
        _buildPath((p) => p
          ..moveTo(0.5, 0.15)
          ..arcToPoint(const Offset(0.5, 0.85), radius: const Radius.circular(0.35), clockwise: false)
          ..arcToPoint(const Offset(0.5, 0.15), radius: const Radius.circular(0.35), clockwise: false)),
        '1  Círculo grande'),
  ],
  'o': [
    _TraceStep(
        _buildPath((p) => p
          ..moveTo(0.5, 0.35)
          ..arcToPoint(const Offset(0.5, 0.80), radius: const Radius.circular(0.25), clockwise: false)
          ..arcToPoint(const Offset(0.5, 0.35), radius: const Radius.circular(0.25), clockwise: false)),
        '1  Círculo pequeño'),
  ],
  'U': [
    _TraceStep(
        _buildPath((p) => p
          ..moveTo(0.25, 0.15)
          ..lineTo(0.25, 0.60)
          ..arcToPoint(const Offset(0.75, 0.60), radius: const Radius.circular(0.25), clockwise: false)
          ..lineTo(0.75, 0.15)),
        '1  Baja, da vuelta y sube'),
  ],
  'u': [
    _TraceStep(
        _buildPath((p) => p
          ..moveTo(0.25, 0.35)
          ..lineTo(0.25, 0.65)
          ..arcToPoint(const Offset(0.75, 0.65), radius: const Radius.circular(0.25), clockwise: false)),
        '1  Baja y gira'),
    _TraceStep(
        _buildPath((p) => p..moveTo(0.75, 0.35)..lineTo(0.75, 0.85)), '2  Baja'),
  ],
};

class _VowelTracingSectionState extends State<VowelTracingSection>
    with TickerProviderStateMixin {
  int _activeStep = 0;
  bool _done = false;
  int _errorCount = 0;
  double _traceProgress = 0.0;
  late List<_TraceStep> _steps;
  late AnimationController _arrowBounce;
  late Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _steps = _traceSteps[widget.letter] ??
        [
          _TraceStep(
            _buildPath((p) => p..moveTo(0.2, 0.1)..lineTo(0.8, 0.9)), 'Traza la letra')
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

    // Transform path to physical coordinates
    final matrix = Matrix4.diagonal3Values(w, h, 1.0);
    final transformedPath = active.path.transform(matrix.storage);
    
    // Evaluate distance and progress
    final metrics = transformedPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    
    final metric = metrics.first; 
    final pathLength = metric.length;
    
    final currentDistance = _traceProgress * pathLength;
    
    // Search ahead up to 70 pixels for the closest touch
    bool foundProgress = false;
    for (double d = currentDistance; d <= currentDistance + 70.0 && d <= pathLength; d += 2.0) {
      final tangent = metric.getTangentForOffset(d);
      if (tangent != null && (tangent.position - localPos).distance < 40.0) {
        _traceProgress = d / pathLength;
        foundProgress = true;
      }
    }
    
    if (foundProgress) {
      if (_traceProgress > 0.98) {
        _advanceStep();
      } else {
        setState(() {}); // trigger rebuild to show progress
      }
    } else {
      // If they drag way off the current progress head
      final headTangent = metric.getTangentForOffset(currentDistance);
      if (headTangent != null && (headTangent.position - localPos).distance > 60.0) {
         setState(() {
           _errorCount++;
         });
      }
    }
  }

  void _advanceStep() {
    setState(() {
      _traceProgress = 0.0;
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
                : 'Desliza tu dedo sin soltar a lo largo de la guía.',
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
                    traceProgress: _traceProgress,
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
                        traceProgress: _traceProgress,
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
                   Icon(Icons.gesture, color: widget.vowel.color),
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
  final double traceProgress;
  final Color color;
  final double bounceOffset;

  _TracingPainter({
    required this.letter,
    required this.steps,
    required this.activeStep,
    required this.traceProgress,
    required this.color,
    required this.bounceOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final matrix = Matrix4.diagonal3Values(w, h, 1.0);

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
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < activeStep && i < steps.length; i++) {
        final p = steps[i].path.transform(matrix.storage);
        canvas.drawPath(p, donePaint);
    }

    // ── Active step (bouncing arrow and progress) ─────────────────────
    if (activeStep < steps.length) {
      final step = steps[activeStep];
      final p = step.path.transform(matrix.storage);
      
      // Draw ghost path
      final ghostPaint = Paint()
        ..color = Colors.grey.withAlpha(80)
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(p, ghostPaint);
      
      // Extract painted progress
      final metrics = p.computeMetrics().toList();
      if (metrics.isNotEmpty) {
         final metric = metrics.first;
         final progressPath = metric.extractPath(0.0, traceProgress * metric.length);
         
         final progressPaint = Paint()
            ..color = color
            ..strokeWidth = 16
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke;
            
         canvas.drawPath(progressPath, progressPaint);
         
         // Arrow head pointing to tangent at current progress
         final currentDistance = traceProgress * metric.length;
         final tangent = metric.getTangentForOffset(currentDistance);
         if (tangent != null) {
            // Bouncing movement back and forth
            final bo = -tangent.vector * bounceOffset;
            final arrowPos = tangent.position + bo;
            
            _drawArrowHead(canvas, arrowPos, tangent.vector, color);
         }
      }
    }
  }

  void _drawArrowHead(Canvas c, Offset pos, Offset direction, Color color) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
      
    // Arrow head
    final ux = direction.dx;
    final uy = direction.dy;
    const arrowLen = 16.0;
    const arrowAngle = 0.5;
    
    // Reverse direction slightly to point *along* the path forward
    final p1 = Offset(
        pos.dx - arrowLen * (ux * cos(arrowAngle) - uy * sin(arrowAngle)),
        pos.dy - arrowLen * (uy * cos(arrowAngle) + ux * sin(arrowAngle)));
    final p2 = Offset(
        pos.dx - arrowLen * (ux * cos(-arrowAngle) - uy * sin(-arrowAngle)),
        pos.dy - arrowLen * (uy * cos(-arrowAngle) + ux * sin(-arrowAngle)));
        
    c.drawLine(pos, p1, p);
    c.drawLine(pos, p2, p);
    
    // Inner filled triangle for a nice look
    final fillP = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final path = Path()..moveTo(pos.dx, pos.dy)..lineTo(p1.dx, p1.dy)..lineTo(p2.dx, p2.dy)..close();
    c.drawPath(path, fillP);
  }

  @override
  bool shouldRepaint(_TracingPainter old) =>
      old.activeStep != activeStep || 
      old.traceProgress != traceProgress ||
      old.bounceOffset != bounceOffset;
}
