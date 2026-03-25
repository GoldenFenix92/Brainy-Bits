import 'dart:ui';
import 'package:flutter/material.dart';

class PauseOverlay extends StatelessWidget {
  final bool isPaused;
  final VoidCallback onResume;
  final VoidCallback onMenu;

  const PauseOverlay({
    super.key,
    required this.isPaused,
    required this.onResume,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    if (!isPaused) return const SizedBox.shrink();

    return Stack(
      children: [
        // Efecto de desenfoque para evitar trampas
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.black.withValues(alpha: 0.4)),
          ),
        ),
        Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('PAUSA', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.play_arrow, size: 28),
                    label: const Text('Reanudar', style: TextStyle(fontSize: 22)),
                    onPressed: onResume,
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.exit_to_app, size: 28),
                    label: const Text('Salir al Menú', style: TextStyle(fontSize: 22)),
                    onPressed: onMenu,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
