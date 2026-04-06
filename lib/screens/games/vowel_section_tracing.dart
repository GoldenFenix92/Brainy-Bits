import 'dart:math';
import 'package:flutter/material.dart';

import '../../widgets/failure_flash.dart';
import 'alphabet_game_screen.dart';
import 'alphabet_svg_box.dart';
import 'alphabet_tracing_data.dart';

Matrix4 getTracingMatrix(String letter, double w, double h, {bool useSvg = false}) {
  if (useSvg && kAlphabetSvgBoxes.containsKey(letter)) {
    final svgRect = kAlphabetSvgBoxes[letter]!;
    final double scale = min(w / svgRect.width, h / svgRect.height);
    final double rw = svgRect.width * scale;
    final double rh = svgRect.height * scale;
    final double dx = (w - rw) / 2;
    final double dy = (h - rh) / 2;
    return Matrix4.translationValues(dx, dy, 0.0)
      ..multiply(Matrix4.diagonal3Values(rw, rh, 1.0));
  } else {
    return Matrix4.diagonal3Values(w, h, 1.0);
  }
}

/// Section 2 – Letter Tracing:
/// Shows the letter silhouette in the background, arrow guides overlaid.
/// User must tap each arrow (step) in order to "complete" the trace.
class VowelTracingSection extends StatefulWidget {
  final String letter;
  final VowelData vowel;
  final VoidCallback onComplete;
  final VoidCallback onNext;
  final VoidCallback? onError;
  final bool isCompleted;

  const VowelTracingSection({
    super.key,
    required this.letter,
    required this.vowel,
    required this.onComplete,
    required this.onNext,
    this.onError,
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
final Map<String, List<_TraceStep>> _traceSteps = kAlphabetTracingPaths.map(
  (key, value) => MapEntry(
    key,
    value.map((def) => _TraceStep(def.path, def.instruction)).toList(),
  ),
);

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
    const w = 280.0;
    const h = 280.0;

    // Transform path to physical coordinates mapped to SVG BoxFit.contain bounds
    final matrix = getTracingMatrix(widget.letter, w, h);
    final transformedPath = active.path.transform(matrix.storage);
    
    // Evaluate distance and progress
    final metrics = transformedPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    
    final metric = metrics.first; 
    final pathLength = metric.length;
    
    // Auto-complete tiny tiny strokes (like dots) if tapped nearby
    if (pathLength < 30.0) {
      final startTangent = metric.getTangentForOffset(0);
      if (startTangent != null && (startTangent.position - localPos).distance < 60.0) {
        _traceProgress = 1.0;
        _advanceStep();
        return;
      }
    }

    final currentDistance = _traceProgress * pathLength;
    
    // Search ahead up to 70 pixels for the closest touch
    bool foundProgress = false;
    for (double d = currentDistance; d <= currentDistance + 70.0 && d <= pathLength; d += 2.0) {
      final tangent = metric.getTangentForOffset(d);
      // Increased hit area from 40 to 50 for kids
      if (tangent != null && (tangent.position - localPos).distance < 50.0) {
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
           if (widget.onError != null) widget.onError!();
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          // ── Reference Letter (Non-invasive) ──
          Opacity(
            opacity: 0.25,
            child: Text(
              widget.letter,
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.w900,
                color: widget.vowel.color,
                height: 1.0,
                fontFamily: 'Nunito',
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 280,
                height: 280,
                child: GestureDetector(
                  onPanDown: (details) => _onDrag(details.localPosition),
                  onPanUpdate: (details) => _onDrag(details.localPosition),
                  child: AnimatedBuilder(
                    animation: _bounce,
                    builder: (context, _) => CustomPaint(
                      size: const Size(280, 280),
                      painter: _TracingPainter(
                        letter: widget.letter,
                        steps: _steps,
                        activeStep: _activeStep,
                        traceProgress: _traceProgress,
                        color: widget.vowel.color,
                        bounceOffset: _bounce.value,
                        useSvgBackground: false,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // ── Next Button ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AnimatedOpacity(
              opacity: _done ? 1.0 : 0.35,
              duration: const Duration(milliseconds: 400),
              child: ElevatedButton.icon(
                onPressed: _done ? widget.onNext : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.vowel.color,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text(
                  '¡Siguiente!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          if (_errorCount > 0)
            FailureFlash(key: ValueKey('trace_fail_$_errorCount')),
        ],
      ),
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
  final bool useSvgBackground;

  _TracingPainter({
    required this.letter,
    required this.steps,
    required this.activeStep,
    required this.traceProgress,
    required this.color,
    required this.bounceOffset,
    this.useSvgBackground = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // ── Letters guides (No silhouette as per user request) ───────────
    final matrix = getTracingMatrix(letter, w, h, useSvg: useSvgBackground);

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
            ..color = Colors.grey.withAlpha(120)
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
