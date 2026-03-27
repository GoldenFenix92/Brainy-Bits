import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:io';
import '../utils/app_assets.dart';
import '../utils/sound_manager.dart';

class GameNotification {
  static void showGameOver({
    required BuildContext context,
    required int level,
    required int score,
    required VoidCallback onRestart,
    required VoidCallback onMenu,
  }) {
    SoundManager.playGameOver();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('¡Juego Terminado!', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, color: Colors.redAccent)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.heart_broken, color: Colors.red, size: 60),
            const SizedBox(height: 10),
            Text('Te quedaste sin vidas en el Nivel $level', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text('Puntos ganados: $score', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10)),
            onPressed: () {
              Navigator.pop(context);
              onMenu();
            },
            child: const Text('Menú', style: TextStyle(fontSize: 18, color: Colors.white)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10)),
            onPressed: () {
              Navigator.pop(context);
              onRestart();
            },
            child: const Text('Reiniciar Juego', style: TextStyle(fontSize: 18, color: Colors.white)),
          )
        ],
      ),
    );
  }

  static void showTurnChange({
    required BuildContext context,
    required String p1Name,
    required int sessionScore,
    required String p2Name,
    required String? p2AvatarPath,
    required String p2AvatarUrl,
    required VoidCallback onNextTurn,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('¡Turno Terminado!', textAlign: TextAlign.center, style: TextStyle(fontSize: 28)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$p1Name: $sessionScore pts', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 15),
            p2AvatarPath != null
                ? CircleAvatar(
                    radius: 40,
                    backgroundImage: kIsWeb
                        ? NetworkImage(p2AvatarPath) as ImageProvider
                        : FileImage(File(p2AvatarPath)),
                  )
                : Text(p2AvatarUrl, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 10),
            Text('¡Turno de $p2Name!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.all(15)),
            onPressed: () {
              Navigator.pop(context);
              onNextTurn();
            },
            child: Text('Jugar $p2Name', style: const TextStyle(fontSize: 20, color: Colors.white)),
          )
        ],
      )
    );
  }

  static void showWinner({
    required BuildContext context,
    required String p1Name,
    required int p1Score,
    String? p1AvatarPath,
    String p1AvatarUrl = '👤',
    required String p2Name,
    required int p2Score,
    String? p2AvatarPath,
    String p2AvatarUrl = '👤',
    required int level,
    required bool hasNextLevel,
    required VoidCallback onMenu,
    required VoidCallback onNextLevel,
  }) {
    String winnerText = p1Score > p2Score
        ? '¡Ganó $p1Name!'
        : (p2Score > p1Score ? '¡Ganó $p2Name!' : '¡Empate!');

    SoundManager.playLevelComplete();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(winnerText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, color: Colors.deepPurple, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Resultados - Nivel $level', style: const TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPlayerResult(p1Name, p1Score, p1AvatarPath, p1AvatarUrl, p1Score >= p2Score),
                const Text('VS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey)),
                _buildPlayerResult(p2Name, p2Score, p2AvatarPath, p2AvatarUrl, p2Score >= p1Score),
              ],
            ),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onMenu();
            },
            child: const Text('Menú Principal', style: TextStyle(fontSize: 16)),
          ),
          if (hasNextLevel)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, 
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                Navigator.pop(context);
                onNextLevel();
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Siguiente', style: TextStyle(fontSize: 18, color: Colors.white)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                ],
              ),
            )
        ],
      )
    );
  }

  static Widget _buildPlayerResult(String name, int score, String? path, String url, bool isWinner) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            if (isWinner)
              const Positioned.fill(
                child: Center(child: CircularProgressIndicator(value: 1, color: Colors.amber, strokeWidth: 4)),
              ),
            path != null
                ? CircleAvatar(
                    radius: 35,
                    backgroundImage: kIsWeb
                        ? NetworkImage(path) as ImageProvider
                        : FileImage(File(path)),
                  )
                : Text(url, style: const TextStyle(fontSize: 45)),
            if (isWinner)
              Positioned(
                bottom: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(10)),
                  child: const Text('WINNER', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('$score pts', style: TextStyle(fontSize: 16, color: isWinner ? Colors.green : Colors.grey)),
      ],
    );
  }

  static void showLevelComplete({
    required BuildContext context,
    required int level,
    required int score,
    required bool hasNextLevel,
    required VoidCallback onMenu,
    required VoidCallback onNextLevel,
  }) {
    SoundManager.playLevelComplete();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('¡Felicidades!', textAlign: TextAlign.center, style: TextStyle(fontSize: 30)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('¡Terminaste el Nivel $level!', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 10),
            Text('Puntos ganados: $score', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.all(15)),
            onPressed: () {
              Navigator.pop(context);
              onMenu();
            },
            child: const Text('Menú', style: TextStyle(fontSize: 20, color: Colors.white)),
          ),
          if (hasNextLevel)
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.all(15)),
              onPressed: () {
                Navigator.pop(context);
                onNextLevel();
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Siguiente', style: TextStyle(fontSize: 20, color: Colors.white)),
                  const SizedBox(width: 8),
                  SvgPicture.asset(AppAssets.uiArrowNext, width: 24, height: 24),
                ],
              ),
            )
        ],
      )
    );
  }

  static Future<bool> showExitConfirmation(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cerrar Juego?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Se perderá tu progreso en este nivel si sales ahora.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continuar Jugando'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Salir al Menú', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;
  }
}
