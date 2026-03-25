import 'package:flutter/material.dart';
import 'alphabet_game_screen.dart';

/// Section 5 – Sand Drawing: user draws the letter on a "sand" canvas.
/// Detects if the user has drawn enough strokes to mark as complete.
class VowelSandSection extends StatefulWidget {
  final String letter;
  final VowelData vowel;
  final VoidCallback onComplete;
  final VoidCallback onNext;
  final bool isCompleted;

  const VowelSandSection({
    super.key,
    required this.letter,
    required this.vowel,
    required this.onComplete,
    required this.onNext,
    required this.isCompleted,
  });

  @override
  State<VowelSandSection> createState() => _VowelSandSectionState();
}

class _VowelSandSectionState extends State<VowelSandSection> {
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];
  bool _done = false;
  int _strokeCount = 0;
  static const int _requiredStrokes = 2; // require at least 2 strokes

  void _onPanStart(DragStartDetails d) {
    _currentStroke = [d.localPosition];
  }

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() => _currentStroke.add(d.localPosition));
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() {
      if (_currentStroke.length > 4) {
        _strokes.add(List.of(_currentStroke));
        _strokeCount++;
        if (_strokeCount >= _requiredStrokes && !_done) {
          _done = true;
          if (!widget.isCompleted) widget.onComplete();
        }
      }
      _currentStroke = [];
    });
  }

  void _clearCanvas() {
    setState(() {
      _strokes.clear();
      _strokeCount = 0;
      _done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            children: [
              Text(
                '¡Dibuja la "${widget.letter}" en la arena!',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _done
                    ? '¡Excelente! Tus trazos quedaron perfectos 🌟'
                    : 'Usa el dedo o el mouse para trazar la letra',
                style: TextStyle(
                  fontSize: 13,
                  color: _done
                      ? Colors.green.shade600
                      : Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        // reference letter
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: widget.vowel.color.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Referencia: ',
                  style: TextStyle(fontSize: 14, color: Colors.black54)),
              Text(
                widget.letter,
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: widget.vowel.color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Sand canvas
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: GestureDetector(
                onPanStart: _onPanStart,
                onPanUpdate: _onPanUpdate,
                onPanEnd: _onPanEnd,
                child: CustomPaint(
                  painter: _SandCanvasPainter(
                    strokes: _strokes,
                    currentStroke: _currentStroke,
                    letter: widget.letter,
                    color: widget.vowel.color,
                    isDone: _done,
                  ),
                  child: Container(), // fills available space
                ),
              ),
            ),
          ),
        ),

        // controls
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearCanvas,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.brown.shade400,
                    side: BorderSide(color: Colors.brown.shade300),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.cleaning_services_rounded),
                  label: const Text('Borrar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: AnimatedOpacity(
                  opacity: _done ? 1.0 : 0.35,
                  duration: const Duration(milliseconds: 400),
                  child: ElevatedButton.icon(
                    onPressed: _done ? widget.onNext : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.vowel.color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('¡Completar!',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (!_done)
          Padding(
            padding: const EdgeInsets.only(bottom: 14, top: 4),
            child: Text(
              'Dibuja la letra para continuar ($_strokeCount/$_requiredStrokes trazos)',
              style:
                  TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          )
        else
          const SizedBox(height: 14),
      ],
    );
  }
}

class _SandCanvasPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;
  final String letter;
  final Color color;
  final bool isDone;

  _SandCanvasPainter({
    required this.strokes,
    required this.currentStroke,
    required this.letter,
    required this.color,
    required this.isDone,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ── Sand background ────────────────────────────────────────────────
    final bgPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFD4A96A),
          const Color(0xFFC49055),
          const Color(0xFFE2B97A),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // ── Sand texture dots ──────────────────────────────────────────────
    final dotPaint = Paint()
      ..color = const Color(0xFFBF8B50).withAlpha(80)
      ..style = PaintingStyle.fill;
    // simple grid of tiny dots to simulate sand
    for (double x = 8; x < size.width; x += 18) {
      for (double y = 8; y < size.height; y += 18) {
        canvas.drawCircle(Offset(x, y), 1.2, dotPaint);
      }
    }

    // ── Ghost letter guide ──────────────────────────────────────────────
    final tp = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: size.height * 0.72,
          fontWeight: FontWeight.w900,
          color: Colors.white.withAlpha(28),
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    tp.paint(canvas,
        Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));

    // ── User strokes ───────────────────────────────────────────────────
    final strokePaint = Paint()
      ..color = isDone ? Colors.green.shade700 : Colors.brown.shade900
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, strokePaint);
    }

    // current stroke
    if (currentStroke.length >= 2) {
      final path = Path()
        ..moveTo(currentStroke.first.dx, currentStroke.first.dy);
      for (int i = 1; i < currentStroke.length; i++) {
        path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
      }
      canvas.drawPath(path, strokePaint);
    }

    // ── Done overlay ────────────────────────────────────────────────────
    if (isDone) {
      final successPaint = Paint()
        ..color = Colors.green.withAlpha(25)
        ..style = PaintingStyle.fill;
      canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, size.height), successPaint);
    }
  }

  @override
  bool shouldRepaint(_SandCanvasPainter old) =>
      old.strokes != strokes ||
      old.currentStroke != currentStroke ||
      old.isDone != isDone;
}
