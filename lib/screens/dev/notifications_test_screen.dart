import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../widgets/game_notification.dart';
import '../../widgets/pause_overlay.dart';
import '../../widgets/celebration_overlay.dart';
import '../../widgets/failure_flash.dart';
import '../games/alphabet_game_screen.dart';
import '../../utils/app_assets.dart';

class NotificationsTestScreen extends StatefulWidget {
  const NotificationsTestScreen({super.key});

  @override
  State<NotificationsTestScreen> createState() => _NotificationsTestScreenState();
}

class _NotificationsTestScreenState extends State<NotificationsTestScreen> {
  bool _isPaused = false;
  bool _isCelebrating = false;
  bool _isFlashing = false;

  void _triggerFailureFlash() async {
    setState(() => _isFlashing = true);
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) setState(() => _isFlashing = false);
  }

  // --- Vowel Specific Dialogs (cloned from vowel_journey_screen.dart for testing) ---
  void _showVowelCaseComplete(BuildContext context) {
    final v = kVowels[0]; // 'A'
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: v.colorLight,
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
            Text('Aprendiste la "${v.letter}" MAYÚSCULA', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            Text('Ahora aprenderemos la "${v.letter.toLowerCase()}" minúscula', textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: Colors.black54)),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: v.color, 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), 
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12)
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('¡Vamos! →', style: TextStyle(color: Colors.white, fontSize: 18)),
          ),
        ],
      ),
    );
  }

  void _showVowelAllDone(BuildContext context) {
    final v = kVowels[0]; // 'A'
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: v.colorLight,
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
              'Ya conoces la vocal\n"${v.letter}" en mayúscula y minúscula',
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
                  // Explicitly ensuring no color filter is applied by default
                ),
                const SizedBox(height: 16),
                Text(
                  '¡Eres un campeón de las vocales!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: v.color),
                ),
              ],
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: v.color, 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), 
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12)
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver al inicio', style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test de Notificaciones'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: CelebrationOverlay(
        celebrating: _isCelebrating,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionHeader('Diálogos de Notificación Generales'),
                _buildNotificationCard(
                  name: 'Felicidades / Nivel Completado',
                  description: 'Se genera al completar con éxito todos los objetivos de un nivel.',
                  onTap: () => GameNotification.showLevelComplete(
                    context: context,
                    level: 1,
                    score: 500,
                    hasNextLevel: true,
                    onMenu: () {},
                    onNextLevel: () {},
                  ),
                ),
                _buildNotificationCard(
                  name: 'Fin de Partida (Game Over)',
                  description: 'Se genera cuando el jugador pierde todas sus vidas.',
                  onTap: () => GameNotification.showGameOver(
                    context: context,
                    level: 5,
                    score: 1250,
                    onRestartLevel: () {},
                    onRestartFromStart: () {},
                    onMenu: () {},
                  ),
                ),
                _buildNotificationCard(
                  name: 'Confirmación de Salida',
                  description: 'Se genera cuando el usuario intenta salir de un juego en progreso.',
                  onTap: () => GameNotification.showExitConfirmation(context),
                ),
                const Divider(height: 40),
                _buildSectionHeader('Diálogos de Multijugador'),
                _buildNotificationCard(
                  name: 'Cambio de Turno',
                  description: 'Se genera en modo multijugador al terminar el turno de un jugador.',
                  onTap: () => GameNotification.showTurnChange(
                    context: context,
                    p1Name: 'Jugador 1',
                    sessionScore: 100,
                    p2Name: 'Jugador 2',
                    p2AvatarPath: null,
                    p2AvatarUrl: '👧',
                    onNextTurn: () {},
                  ),
                ),
                _buildNotificationCard(
                  name: 'Ganador de la Partida',
                  description: 'Se genera al final de un duelo multijugador mostrando resultados.',
                  onTap: () => GameNotification.showWinner(
                    context: context,
                    p1Name: 'Alex',
                    p1Score: 450,
                    p1AvatarUrl: '🦁',
                    p2Name: 'Luna',
                    p2Score: 320,
                    p2AvatarUrl: '🦊',
                    level: 3,
                    hasNextLevel: true,
                    onMenu: () {},
                    onNextLevel: () {},
                  ),
                ),
                const Divider(height: 40),
                _buildSectionHeader('Diálogos Específicos (Aprendizaje)'),
                _buildNotificationCard(
                  name: 'Vocal - Fase de Caso Completada',
                  description: 'Se genera al terminar las 5 actividades de mayúsculas (o minúsculas).',
                  onTap: () => _showVowelCaseComplete(context),
                ),
                _buildNotificationCard(
                  name: 'Vocal - Aprendizaje Terminado',
                  description: 'Se genera al finalizar el recorrido completo de una vocal.',
                  onTap: () => _showVowelAllDone(context),
                ),
                const Divider(height: 40),
                _buildSectionHeader('Overlays y Efectos Visuales'),
                _buildNotificationCard(
                  name: 'Pantalla de Pausa (PauseOverlay)',
                  description: 'Se genera cuando el usuario presiona el botón de pausa o minimiza la app.',
                  onTap: () => setState(() => _isPaused = true),
                ),
                _buildNotificationCard(
                  name: 'Efecto de Celebración (CelebrationOverlay)',
                  description: 'Animación de confeti/globos que se activa junto con el éxito.',
                  onTap: () {
                    setState(() => _isCelebrating = true);
                    Future.delayed(const Duration(seconds: 4), () {
                      if (mounted) setState(() => _isCelebrating = false);
                    });
                  },
                ),
                _buildNotificationCard(
                  name: 'Flash de Error (FailureFlash)',
                  description: 'Destello rojo rápido cuando el usuario comete un error.',
                  onTap: _triggerFailureFlash,
                ),
              ],
            ),
            if (_isFlashing) const FailureFlash(),
            if (_isPaused)
              PauseOverlay(
                isPaused: _isPaused,
                onResume: () => setState(() => _isPaused = false),
                onMenu: () => setState(() => _isPaused = false),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _buildNotificationCard({
    required String name,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.deepPurpleAccent,
                child: Icon(Icons.notifications_active, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill, color: Colors.deepPurple, size: 32),
            ],
          ),
        ),
      ),
    );
  }
}
