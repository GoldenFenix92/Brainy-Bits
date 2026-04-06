import 'package:flutter/material.dart';
import '../games/alphabet_game_screen.dart';
import '../games/vowel_section_tracing.dart';

class TracingSandboxScreen extends StatefulWidget {
  const TracingSandboxScreen({super.key});

  @override
  State<TracingSandboxScreen> createState() => _TracingSandboxScreenState();
}

class _TracingSandboxScreenState extends State<TracingSandboxScreen> {
  String _currentLetter = 'R';
  bool _completed = false;

  final List<String> _options = [
    'A', 'a', 'B', 'b', 'C', 'c', 'D', 'd', 'E', 'e',
    'F', 'f', 'G', 'g', 'H', 'h', 'I', 'i', 'J', 'j',
    'K', 'k', 'L', 'l', 'M', 'm', 'N', 'n', 'Ñ', 'ñ', 'O', 'o',
    'P', 'p', 'Q', 'q', 'R', 'r', 'S', 's', 'T', 't',
    'U', 'u', 'V', 'v', 'W', 'w', 'X', 'x', 'Y', 'y', 'Z', 'z'
  ];

  @override
  Widget build(BuildContext context) {
    final vowelData = VowelData(
      letter: _currentLetter,
      color: Colors.blueAccent,
      colorLight: Colors.blueAccent.withAlpha(40),
      sound: '',
      examples: const [],
      tracingPath: '',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracing Sandbox'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                   const Text('Letra: ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                   const SizedBox(width: 16),
                   Expanded(
                     child: DropdownButton<String>(
                       value: _options.contains(_currentLetter) ? _currentLetter : 'A',
                       isExpanded: true,
                       items: _options.map((e) => DropdownMenuItem(
                         value: e,
                         child: Text('Letra $e', style: const TextStyle(fontSize: 18)),
                       )).toList(),
                       onChanged: (val) {
                         if (val != null) {
                           setState(() {
                             _currentLetter = val;
                             _completed = false;
                           });
                         }
                       },
                     ),
                   ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: Container(
                color: Colors.grey.shade100,
                child: Center(
                  // Use a fixed aspect ratio or max width to simulate the game screen
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: VowelTracingSection(
                      key: ValueKey(_currentLetter), // Reset state when letter changes
                      vowel: vowelData,
                      letter: _currentLetter,
                      isCompleted: _completed,
                      onComplete: () {
                        setState(() {
                          _completed = true;
                        });
                      },
                      onNext: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Siguiente Sección!')),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
