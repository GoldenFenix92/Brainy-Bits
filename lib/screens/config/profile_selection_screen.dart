import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../utils/app_assets.dart';
import '../../providers/app_state_provider.dart';
import 'adult_settings_screen.dart';
import '../games/game_mode_selection_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:io';

class ProfileSelectionScreen extends ConsumerWidget {
  const ProfileSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);

    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        title: const Text('¿Quién va a jugar?', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.orange,
        actions: [
          // Botón para cerrar la aplicación (Más llamativo y con confirmación)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.power_settings_new, color: Colors.white, size: 20),
              label: const Text('Salir', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('¿Cerrar BrainyBits?'),
                    content: const Text('¿Estás seguro de que quieres salir del juego?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Continuar Jugando'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        onPressed: () {
                          // Cierre total del proceso
                          if (kIsWeb) {
                            // En web no se puede cerrar la pestaña por seguridad habitualmente, pero cerramos sesión
                            Navigator.pop(context);
                          } else {
                            SystemChannels.platform.invokeMethod('SystemNavigator.pop');
                            exit(0);
                          }
                        },
                        child: const Text('Salir'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          // Botón visual con protección "Puerta Parental"
          GestureDetector(
            onTap: () {
              int a = Random().nextInt(5) + 1;
              int b = Random().nextInt(5) + 1;
              int correct = a + b;
              final TextEditingController controller = TextEditingController();

              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Zona para Padres'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Para entrar, resuelve esto:'),
                      const SizedBox(height: 10),
                      Text('$a + $b = ?', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Respuesta'),
                      )
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                      onPressed: () {
                        if (controller.text == correct.toString()) {
                          Navigator.pop(context); // Cierra diálogo
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AdultSettingsScreen()),
                          );
                        } else {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Respuesta incorrecta')));
                        }
                      },
                      child: const Text('Entrar')
                    )
                  ]
                )
              );
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Icon(Icons.settings, color: Colors.white, size: 28),
            ),
          )
        ],
      ),
      body: profiles.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No hay niños registrados.', style: TextStyle(fontSize: 24)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      backgroundColor: Colors.blueAccent,
                    ),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text('Ir a ajustes', style: TextStyle(fontSize: 18, color: Colors.white)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdultSettingsScreen()),
                      );
                    },
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    itemCount: profiles.length,
                    itemBuilder: (context, index) {
                      final profile = profiles[index];
                      return GestureDetector(
                        onTap: () {
                          ref.read(isMultiplayerModeProvider.notifier).state = false;
                          ref.read(activeProfileProvider.notifier).state = profile;
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const GameModeSelectionScreen()),
                          );
                        },
                        child: Card(
                          color: Colors.white,
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: FittedBox(
                                        fit: BoxFit.contain,
                                        child: profile.localAvatarPath != null
                                            ? CircleAvatar(
                                                radius: 50,
                                                backgroundImage: kIsWeb 
                                                    ? NetworkImage(profile.localAvatarPath!) as ImageProvider
                                                    : FileImage(File(profile.localAvatarPath!)),
                                              )
                                            : SvgPicture.asset(profile.avatarUrl, width: 60, height: 60),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Expanded(
                                    flex: 1,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        profile.name,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orangeAccent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Score display
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(AppAssets.uiScoreStar, width: 14, height: 14),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${profile.score} pts',
                                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
