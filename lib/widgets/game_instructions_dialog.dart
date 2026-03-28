import 'package:flutter/material.dart';

class InstructionStep {
  final String title;
  final String description;
  final Widget visual;

  const InstructionStep({
    required this.title,
    required this.description,
    required this.visual,
  });
}

class GameInstructionsDialog extends StatefulWidget {
  final List<InstructionStep> steps;
  final VoidCallback onComplete;

  const GameInstructionsDialog({
    super.key,
    required this.steps,
    required this.onComplete,
  });

  static Future<void> show({
    required BuildContext context,
    required List<InstructionStep> steps,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => GameInstructionsDialog(
        steps: steps,
        onComplete: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  State<GameInstructionsDialog> createState() => _GameInstructionsDialogState();
}

class _GameInstructionsDialogState extends State<GameInstructionsDialog> {
  int _currentIndex = 0;

  void _nextStep() {
    if (_currentIndex < widget.steps.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_currentIndex];
    final isLast = _currentIndex == widget.steps.length - 1;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: Container(
          width: 450, // Max width for tablets coherence
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade50, Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.blue.shade200, width: 4),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 15,
                offset: Offset(0, 8),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                decoration: BoxDecoration(
                  color: Colors.blue.shade400,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                width: double.infinity,
                child: const Text(
                  'CÓMO JUGAR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Visual Area 
                    Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blue.shade100, width: 2),
                      ),
                      child: Center(
                        child: step.visual, // Animated or static visual
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Title
                    Text(
                      step.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Description
                    Text(
                      step.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // Action Buttons / Indicators
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Dots indicator
                    Row(
                      children: List.generate(
                        widget.steps.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 6),
                          height: 10,
                          width: _currentIndex == index ? 24 : 10,
                          decoration: BoxDecoration(
                            color: _currentIndex == index
                                ? Colors.blue.shade600
                                : Colors.blue.shade200,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),

                    // Next / Play Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isLast ? Colors.green.shade500 : Colors.blue.shade500,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 4,
                      ),
                      onPressed: _nextStep,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isLast ? '¡A JUGAR!' : 'SIGUIENTE',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          if (!isLast) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
