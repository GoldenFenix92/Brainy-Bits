import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/app_state_provider.dart';
import '../../utils/app_assets.dart';
import '../../widgets/game_instructions_dialog.dart';
import 'vowel_journey_screen.dart';
import 'alphabet_data.dart';

// ─── Data model ────────────────────────────────────────────────────────────

class VowelAssetExample {
  final String assetPath;
  final String label; // word that starts with the vowel
  const VowelAssetExample({required this.assetPath, required this.label});
}

class VowelData {
  final String letter; // e.g. 'A'
  final String sound; // e.g. 'como en ✨AVIÓN✨'
  final Color color;
  final Color colorLight;
  final List<VowelAssetExample> examples;
  final String tracingPath; // SVG path data for the uppercase letter shape

  const VowelData({
    required this.letter,
    required this.sound,
    required this.color,
    required this.colorLight,
    required this.examples,
    required this.tracingPath,
  });
}

// Assets that START with each vowel (for drag & balloon games)
const Map<String, List<String>> kVowelStartAssets = {
  'A': [
    AppAssets.objAirplane,
    AppAssets.animalSpider,
    AppAssets.natureTree,
    AppAssets.animalOstrich,
    AppAssets.animalBee, 
  ],
  'E': [
    AppAssets.animalElephant,
    AppAssets.uiGlowStar,
    AppAssets.animalScorpion,
    AppAssets.animalBeetle, 
  ],
  'I': [
    AppAssets.natureIsland,
    AppAssets.animalLizard,
    AppAssets.animalCricket,
    AppAssets.objIceCube,
  ],
  'O': [
    AppAssets.animalBear,
    AppAssets.animalSheep,
    AppAssets.animalCaterpillar,
    AppAssets.animalOrangutan,
    AppAssets.natureOceanWave,
  ],
  'U': [
    AppAssets.animalUnicorn,
    AppAssets.foodGrapesPurple,
    AppAssets.objTools,
    AppAssets.natureMilkyWay, 
  ],
};

final List<VowelData> kVowels = [
  VowelData(
    letter: 'A',
    sound:
        'como en ||${AppAssets.objAirplane}|| Avión y ||${AppAssets.natureTree}|| Árbol',
    color: Colors.red.shade500,
    colorLight: Colors.red.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.objAirplane, label: 'Avión'),
      VowelAssetExample(assetPath: AppAssets.animalSpider, label: 'Araña'),
      VowelAssetExample(assetPath: AppAssets.natureTree, label: 'Árbol'),
      VowelAssetExample(assetPath: AppAssets.animalOstrich, label: 'Avestruz'),
    ],
    tracingPath: 'A',
  ),
  VowelData(
    letter: 'E',
    sound:
        'como en ||${AppAssets.animalElephant}|| Elefante y ||${AppAssets.uiGlowStar}|| Estrella',
    color: Colors.orange.shade600,
    colorLight: Colors.orange.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalElephant, label: 'Elefante'),
      VowelAssetExample(assetPath: AppAssets.uiGlowStar, label: 'Estrella'),
      VowelAssetExample(assetPath: AppAssets.animalScorpion, label: 'Escorpión'),
      VowelAssetExample(assetPath: AppAssets.animalBeetle, label: 'Escarabajo'),
    ],
    tracingPath: 'E',
  ),
  VowelData(
    letter: 'I',
    sound:
        'como en ||${AppAssets.natureIsland}|| Isla y ||${AppAssets.animalLizard}|| Iguana',
    color: Colors.green.shade600,
    colorLight: Colors.green.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.natureIsland, label: 'Isla'),
      VowelAssetExample(assetPath: AppAssets.animalLizard, label: 'Iguana'),
      VowelAssetExample(assetPath: AppAssets.animalCricket, label: 'Insecto'),
      VowelAssetExample(assetPath: AppAssets.objIceCube, label: 'Iceberg'),
    ],
    tracingPath: 'I',
  ),
  VowelData(
    letter: 'O',
    sound:
        'como en ||${AppAssets.animalBear}|| Oso y ||${AppAssets.animalSheep}|| Oveja',
    color: Colors.blue.shade600,
    colorLight: Colors.blue.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalBear, label: 'Oso'),
      VowelAssetExample(assetPath: AppAssets.animalSheep, label: 'Oveja'),
      VowelAssetExample(assetPath: AppAssets.animalCaterpillar, label: 'Oruga'),
      VowelAssetExample(assetPath: AppAssets.animalOrangutan, label: 'Orangután'),
    ],
    tracingPath: 'O',
  ),
  VowelData(
    letter: 'U',
    sound:
        'como en ||${AppAssets.animalUnicorn}|| Unicornio y ||${AppAssets.foodGrapesPurple}|| Uvas',
    color: Colors.purple.shade600,
    colorLight: Colors.purple.shade50,
    examples: const [
      VowelAssetExample(assetPath: AppAssets.animalUnicorn, label: 'Unicornio'),
      VowelAssetExample(assetPath: AppAssets.foodGrapesPurple, label: 'Uvas'),
      VowelAssetExample(assetPath: AppAssets.objTools, label: 'Útiles'),
      VowelAssetExample(assetPath: AppAssets.natureMilkyWay, label: 'Universo'),
    ],
    tracingPath: 'U',
  ),
];

// ─── Main Screen: Vowel Selector ─────────────────────────────────────────

class AlphabetGameScreen extends ConsumerStatefulWidget {
  final int level;
  final bool isVowelsOnly;

  const AlphabetGameScreen({
    super.key,
    required this.level,
    this.isVowelsOnly = true,
  });

  @override
  ConsumerState<AlphabetGameScreen> createState() => _AlphabetGameScreenState();
}

class _AlphabetGameScreenState extends ConsumerState<AlphabetGameScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.level == 1) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          final hasShown = activeProfile.tutorialsShown[widget.isVowelsOnly ? 'vowels' : 'alphabet'] ?? false;
          if (!hasShown) {
             _showInstructions(isFirstTime: true);
          }
        } else {
           _showInstructions();
        }
      }
    });
  }

  void _showInstructions({bool isFirstTime = false}) {
    GameInstructionsDialog.show(
      context: context,
      steps: [
        InstructionStep(
          title: widget.isVowelsOnly ? 'Aprende las Vocales' : 'El Abecedario',
          description: 'Selecciona una letra tocándola para iniciar un emocionante viaje de 5 actividades divertidas.',
          visual: const Icon(Icons.touch_app, size: 80, color: Colors.redAccent),
        ),
      ]
    ).then((_) {
      if (isFirstTime) {
        final activeProfile = ref.read(activeProfileProvider);
        if (activeProfile != null) {
          ref.read(profilesProvider.notifier).markTutorialShown(activeProfile.id, widget.isVowelsOnly ? 'vowels' : 'alphabet');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(widget.isVowelsOnly ? '🔤 Aprende las Vocales' : '🔤 El Abecedario'),
        ),
        backgroundColor: Colors.red.shade400,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, size: 28),
            onPressed: () => _showInstructions(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.red.shade400, Colors.orange.shade400],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.isVowelsOnly
                          ? '¡Elige una vocal para aprender!'
                          : '¡Elige una letra para aprender!',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Aprenderás a reconocerla, trazarla y usarla',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withAlpha(220),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Vowel Cards Grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: GridView.builder(
                  cacheExtent: 1000,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 160,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: widget.isVowelsOnly ? kVowels.length : kAlphabetDataOrdered.length,
                  itemBuilder: (context, index) {
                    final vowel = widget.isVowelsOnly ? kVowels[index] : kAlphabetDataOrdered[index];
                    return _VowelCard(vowel: vowel);
                  },
                ),
              ),
            ),

            // Info footer
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: Colors.grey.shade500),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.isVowelsOnly
                          ? 'Cada vocal tiene 5 actividades divertidas'
                          : 'Cada letra tiene 5 actividades divertidas',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Vowel Selector Card ─────────────────────────────────────────────────

class _VowelCard extends StatefulWidget {
  final VowelData vowel;
  const _VowelCard({required this.vowel});

  @override
  State<_VowelCard> createState() => _VowelCardState();
}

class _VowelCardState extends State<_VowelCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween<double>(begin: 1.0, end: 0.92)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTap() {
    _ctrl.forward().then((_) => _ctrl.reverse());
    Future.delayed(const Duration(milliseconds: 80), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VowelJourneyScreen(vowel: widget.vowel),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.vowel;
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        _onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: AspectRatio(
          aspectRatio: 0.85,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [v.color, v.color.withAlpha(200)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: v.color.withAlpha(130),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Text(
                        v.letter,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          fontFamily: 'Nunito',
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        v.letter.toLowerCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withAlpha(200),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    flex: 2,
                    child: SvgPicture.asset(
                      v.examples.first.assetPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
