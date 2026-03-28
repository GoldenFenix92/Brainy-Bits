import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/app_state_provider.dart';
import '../../utils/app_assets.dart';
import 'game_screen.dart';
import 'counting_game_screen.dart';
import 'math_game_screen.dart';
import 'word_game_screen.dart';
import 'sorting_game_screen.dart';
import 'word_order_game_screen.dart';
import 'alphabet_game_screen.dart';
import 'color_game_screen.dart';
import 'shell_game_screen.dart';
import 'find_differences_screen.dart';
import 'word_search_screen.dart';
import 'crossword_screen.dart';
import 'hidden_object_screen.dart';

class GameModeSelectionScreen extends ConsumerWidget {
  const GameModeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeProfile = ref.watch(activeProfileProvider);
    final profiles = ref.watch(profilesProvider);
    final isMultiplayer = ref.watch(isMultiplayerModeProvider);
    final currentTurn = ref.watch(currentPlayerTurnProvider);

    final currentProfile = isMultiplayer
        ? (profiles.isNotEmpty ? profiles[currentTurn] : null)
        : activeProfile;

    final modes = [
      _GameModeData(
        iconPath: AppAssets.uiIconMath,
        title: 'Cuenta y Gana',
        subtitle: 'Cuenta los objetos y elige el número',
        ageLabel: '3 – 6 años',
        color: Colors.blue.shade400,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => CountingGameScreen(level: currentProfile?.unlockedLevels['counting'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconPlus,
        title: 'Calcula Rápido',
        subtitle: 'Sumas, restas, ×, ÷ contrarreloj',
        ageLabel: '5 – 10 años',
        color: Colors.orange.shade600,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => MathGameScreen(level: currentProfile?.unlockedLevels['math'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconCompleteWord,
        title: 'Completa la Palabra',
        subtitle: 'Escoge la letra que falta',
        ageLabel: '4 – 8 años',
        color: Colors.green.shade500,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => WordGameScreen(level: currentProfile?.unlockedLevels['word_complete'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconSort,
        title: 'Clasifica',
        subtitle: 'Arrastra y ordena por color y forma',
        ageLabel: '3 – 7 años',
        color: Colors.purple.shade400,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => SortingGameScreen(level: currentProfile?.unlockedLevels['sorting'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconWords,
        title: 'Ordena las Palabras',
        subtitle: 'Ordena las letras para formar la palabra',
        ageLabel: '5 – 12 años',
        color: Colors.indigo.shade500,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => WordOrderGameScreen(level: currentProfile?.unlockedLevels['word_order'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconAbc,
        title: 'Vocales',
        subtitle: 'Aprende A, E, I, O, U paso a paso',
        ageLabel: '2 – 5 años',
        color: Colors.red.shade400,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    AlphabetGameScreen(level: currentProfile?.unlockedLevels['vowels'] ?? 1, isVowelsOnly: true))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconBcd,
        title: 'Abecedario',
        subtitle: 'Descubre todas las letras hasta la Z',
        ageLabel: '4 – 7 años',
        color: Colors.pink.shade500,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    AlphabetGameScreen(level: currentProfile?.unlockedLevels['alphabet'] ?? 1, isVowelsOnly: false))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconColors,
        title: 'Aprende los Colores',
        subtitle: 'Arrastra, colorea y descubre colores',
        ageLabel: '2 – 5 años',
        color: Colors.pink.shade400,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ColorGameScreen(level: currentProfile?.unlockedLevels['colors'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconMemory,
        title: 'Memoria',
        subtitle: 'Encuentra las parejas de cartas',
        ageLabel: '3 – 12 años',
        color: Colors.teal.shade500,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => GameScreen(level: currentProfile?.unlockedLevels['memory'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconMagic,
        title: 'Dónde está',
        subtitle: 'Encuentra la bolita escondida',
        ageLabel: '4 – 12 años',
        color: Colors.red.shade500,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ShellGameScreen(level: currentProfile?.unlockedLevels['shell'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconDiff,
        title: 'Encuentra Diferencias',
        subtitle: 'Busca los cambios entre imágenes',
        ageLabel: '3 – 10 años',
        color: Colors.orange.shade400,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => FindDifferencesScreen(level: currentProfile?.unlockedLevels['find_differences'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconWordSearch, // Reusing Words for Search
        title: 'Sopa de Letras',
        subtitle: 'Busca las palabras ocultas',
        ageLabel: '5 – 12 años',
        color: Colors.blue.shade600,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => WordSearchScreen(level: currentProfile?.unlockedLevels['word_search'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconCrossword,
        title: 'Crucigrama',
        subtitle: 'Resuelve el reto de palabras',
        ageLabel: '6 – 12 años',
        color: Colors.purple.shade500,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => CrosswordScreen(level: currentProfile?.unlockedLevels['crossword'] ?? 1))),
      ),
      _GameModeData(
        iconPath: AppAssets.uiIconSearch,
        title: 'Busca Objetos',
        subtitle: 'Encuentra el objeto escondido',
        ageLabel: '4 – 10 años',
        color: Colors.blue.shade700,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => HiddenObjectScreen(level: currentProfile?.unlockedLevels['hidden_object'] ?? 1))),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.yellow.shade50,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (currentProfile != null) ...[
              currentProfile.localAvatarPath != null
                  ? CircleAvatar(
                      radius: 20,
                      backgroundImage: kIsWeb
                          ? NetworkImage(currentProfile.localAvatarPath!)
                              as ImageProvider
                          : FileImage(File(currentProfile.localAvatarPath!)),
                    )
                  : CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white24,
                      child: SvgPicture.asset(currentProfile.avatarUrl,
                          width: 40, height: 40),
                    ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMultiplayer
                        ? '¡Turno de ${currentProfile?.name ?? ''}!'
                        : '¡Hola ${currentProfile?.name ?? 'Jugador'}!',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(AppAssets.uiScoreStar,
                          width: 14, height: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${currentProfile?.score ?? 0} pts',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── 2-Player Toggle ────────────────────────────────────────────
            _MultiplayerToggle(
              isMultiplayer: isMultiplayer,
              profiles: profiles,
              onToggle: (val) {
                ref.read(isMultiplayerModeProvider.notifier).state = val;
                if (!val) {
                  // Reset turn and scores when disabling
                  ref.read(currentPlayerTurnProvider.notifier).state = 0;
                  ref.read(player1ScoreProvider.notifier).state = 0;
                  ref.read(player2ScoreProvider.notifier).state = 0;
                }
              },
            ),
            // ── Mode Grid ─────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿Qué quieres practicar hoy?',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: GridView.builder(
                        itemCount: modes.length,
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          childAspectRatio: 1.05,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemBuilder: (context, i) =>
                            _GameModeCard(data: modes[i]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Multiplayer Toggle ─────────────────────────────────────────────────────

class _MultiplayerToggle extends StatelessWidget {
  final bool isMultiplayer;
  final List<dynamic> profiles;
  final ValueChanged<bool> onToggle;

  const _MultiplayerToggle({
    required this.isMultiplayer,
    required this.profiles,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final canMultiplayer = profiles.length >= 2;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isMultiplayer
              ? [Colors.deepPurple.shade400, Colors.deepPurple.shade600]
              : [Colors.grey.shade200, Colors.grey.shade300],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: isMultiplayer
                ? Colors.deepPurple.withAlpha(120)
                : Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            isMultiplayer
                ? AppAssets.uiIconMultiplayer
                : AppAssets.uiIconSingleplayer,
            width: 30,
            height: 30,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMultiplayer
                      ? '¡Modo 2 Jugadores Activo!'
                      : 'Modo 1 Jugador',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isMultiplayer ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  isMultiplayer
                      ? 'Ambos jugadores compiten en el mismo modo'
                      : canMultiplayer
                          ? 'Toca el botón para jugar juntos'
                          : 'Necesitas 2 perfiles para activar este modo',
                  style: TextStyle(
                    fontSize: 11,
                    color: isMultiplayer ? Colors.white70 : Colors.black45,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isMultiplayer,
            onChanged: canMultiplayer ? onToggle : null,
            activeThumbColor: Colors.white,
            activeTrackColor: Colors.deepPurple.shade300,
            inactiveThumbColor: Colors.deepPurple,
            inactiveTrackColor: Colors.grey.shade400,
          ),
        ],
      ),
    );
  }
}

// ── Mode Card ───────────────────────────────────────────────────────────────

class _GameModeData {
  final String iconPath;
  final String title;
  final String subtitle;
  final String ageLabel;
  final Color color;
  final VoidCallback onTap;

  const _GameModeData({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.ageLabel,
    required this.color,
    required this.onTap,
  });
}

class _GameModeCard extends StatefulWidget {
  final _GameModeData data;
  const _GameModeCard({required this.data});

  @override
  State<_GameModeCard> createState() => _GameModeCardState();
}

class _GameModeCardState extends State<_GameModeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.94)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        d.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          decoration: BoxDecoration(
            color: d.color,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: d.color.withAlpha(140),
                  blurRadius: 8,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  d.iconPath,
                  width: 40,
                  height: 40,
                ),
                const SizedBox(height: 6),
                FittedBox(
                  child: Text(d.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
                const SizedBox(height: 4),
                Text(d.subtitle,
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(fontSize: 10, color: Colors.white70)),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: Colors.white.withAlpha(55),
                      borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(AppAssets.uiIconAge,
                          width: 10, height: 10),
                      const SizedBox(width: 4),
                      Text(d.ageLabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ],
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
