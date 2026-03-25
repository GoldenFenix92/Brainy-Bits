import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_state_provider.dart';
import 'game_screen.dart';

class LevelSelectionScreen extends ConsumerWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeProfile = ref.watch(activeProfileProvider);

    if (activeProfile == null) {
      return const Scaffold(body: Center(child: Text('Error: No has seleccionado perfil')));
    }

    // Calcula el nivel recomendado según la edad (aunque puede empezar de 1 si quiere subir progresivamente)
    int recommendedLevel;
    String levelName;
    if (activeProfile.age <= 4) {
      recommendedLevel = 1;
      levelName = "Nivel 1 (Ideal)";
    } else if (activeProfile.age <= 6) {
      recommendedLevel = 3;
      levelName = "Nivel 3 (Recomendado)";
    } else if (activeProfile.age <= 8) {
      recommendedLevel = 5;
      levelName = "Nivel 5 (Recomendado)";
    } else if (activeProfile.age <= 10) {
      recommendedLevel = 7;
      levelName = "Nivel 7 (Desafiante)";
    } else {
      recommendedLevel = 9;
      levelName = "Nivel 9 (Experto)";
    }

    return Scaffold(
      backgroundColor: Colors.lightGreen.shade50,
      appBar: AppBar(
        title: Text('¡Hola ${activeProfile.name}!'),
        backgroundColor: Colors.lightGreen,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      const Text('Tu nivel recomendado:', style: TextStyle(fontSize: 20)),
                      const SizedBox(height: 10),
                      Text(
                        levelName,
                        style: TextStyle(
                          fontSize: 32, 
                          fontWeight: FontWeight.bold, 
                          color: Colors.green.shade800
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    backgroundColor: Colors.yellow.shade700,
                    elevation: 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => GameScreen(level: recommendedLevel)),
                    );
                  },
                  child: const FittedBox(
                    child: Text(
                      '¡Jugar Nivel Recomendado!', 
                      style: TextStyle(fontSize: 24, color: Colors.black87, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    backgroundColor: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GameScreen(level: 1)),
                    );
                  },
                  child: const FittedBox(
                    child: Text(
                      'Empezar desde el Nivel 1', 
                      style: TextStyle(fontSize: 18, color: Colors.black87, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
