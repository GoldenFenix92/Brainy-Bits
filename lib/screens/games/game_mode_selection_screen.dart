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
import '../shop/shop_screen.dart';

class _GameModeDef {
  final String id;
  final String iconPath;
  final String title;
  final String subtitle;
  final String ageLabel;
  final Color color;
  final Widget Function(int level) screenBuilder;

  const _GameModeDef({
    required this.id,
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.ageLabel,
    required this.color,
    required this.screenBuilder,
  });
}

final List<_GameModeDef> _kGameModes = [
  _GameModeDef(
    id: 'counting',
    iconPath: AppAssets.uiIconMath,
    title: 'Cuenta y Gana',
    subtitle: 'Cuenta los objetos y elige el número',
    ageLabel: '3 – 6 años',
    color: Colors.blue.shade400,
    screenBuilder: (level) => CountingGameScreen(level: level),
  ),
  _GameModeDef(
    id: 'math',
    iconPath: AppAssets.uiIconPlus,
    title: 'Calcula Rápido',
    subtitle: 'Sumas, restas, ×, ÷ contrarreloj',
    ageLabel: '5 – 10 años',
    color: Colors.orange.shade600,
    screenBuilder: (level) => MathGameScreen(level: level),
  ),
  _GameModeDef(
    id: 'word_complete',
    iconPath: AppAssets.uiIconCompleteWord,
    title: 'Completa la Palabra',
    subtitle: 'Escoge la letra que falta',
    ageLabel: '4 – 8 años',
    color: Colors.green.shade500,
    screenBuilder: (level) => WordGameScreen(level: level),
  ),
  _GameModeDef(
    id: 'sorting',
    iconPath: AppAssets.uiIconSort,
    title: 'Clasifica',
    subtitle: 'Arrastra y ordena por color y forma',
    ageLabel: '3 – 7 años',
    color: Colors.purple.shade400,
    screenBuilder: (level) => SortingGameScreen(level: level),
  ),
  _GameModeDef(
    id: 'word_order',
    iconPath: AppAssets.uiIconWords,
    title: 'Ordena las Palabras',
    subtitle: 'Ordena las letras para formar la palabra',
    ageLabel: '5 – 12 años',
    color: Colors.indigo.shade500,
    screenBuilder: (level) => WordOrderGameScreen(level: level),
  ),
  _GameModeDef(
    id: 'vowels',
    iconPath: AppAssets.uiIconAbc,
    title: 'Vocales',
    subtitle: 'Aprende A, E, I, O, U paso a paso',
    ageLabel: '2 – 5 años',
    color: Colors.red.shade400,
    screenBuilder: (level) => AlphabetGameScreen(level: level, isVowelsOnly: true),
  ),
  _GameModeDef(
    id: 'alphabet',
    iconPath: AppAssets.uiIconBcd,
    title: 'Abecedario',
    subtitle: 'Descubre todas las letras hasta la Z',
    ageLabel: '4 – 7 años',
    color: Colors.pink.shade500,
    screenBuilder: (level) => AlphabetGameScreen(level: level, isVowelsOnly: false),
  ),
  _GameModeDef(
    id: 'colors',
    iconPath: AppAssets.uiIconColors,
    title: 'Aprende los Colores',
    subtitle: 'Arrastra, colorea y descubre colores',
    ageLabel: '2 – 5 años',
    color: Colors.pink.shade400,
    screenBuilder: (level) => ColorGameScreen(level: level),
  ),
  _GameModeDef(
    id: 'memory',
    iconPath: AppAssets.uiIconMemory,
    title: 'Memoria',
    subtitle: 'Encuentra las parejas de cartas',
    ageLabel: '3 – 12 años',
    color: Colors.teal.shade500,
    screenBuilder: (level) => GameScreen(level: level),
  ),
  _GameModeDef(
    id: 'shell',
    iconPath: AppAssets.uiIconMagic,
    title: 'Dónde está',
    subtitle: 'Encuentra la bolita escondida',
    ageLabel: '4 – 12 años',
    color: Colors.red.shade500,
    screenBuilder: (level) => ShellGameScreen(level: level),
  ),
  _GameModeDef(
    id: 'find_differences',
    iconPath: AppAssets.uiIconDiff,
    title: 'Encuentra Diferencias',
    subtitle: 'Busca los cambios entre imágenes',
    ageLabel: '3 – 10 años',
    color: Colors.orange.shade400,
    screenBuilder: (level) => FindDifferencesScreen(level: level),
  ),
  _GameModeDef(
    id: 'word_search',
    iconPath: AppAssets.uiIconWordSearch,
    title: 'Sopa de Letras',
    subtitle: 'Busca las palabras ocultas',
    ageLabel: '5 – 12 años',
    color: Colors.blue.shade600,
    screenBuilder: (level) => WordSearchScreen(level: level),
  ),
  _GameModeDef(
    id: 'crossword',
    iconPath: AppAssets.uiIconCrossword,
    title: 'Crucigrama',
    subtitle: 'Resuelve el reto de palabras',
    ageLabel: '6 – 12 años',
    color: Colors.purple.shade500,
    screenBuilder: (level) => CrosswordScreen(level: level),
  ),
  _GameModeDef(
    id: 'hidden_object',
    iconPath: AppAssets.uiIconSearch,
    title: 'Busca Objetos',
    subtitle: 'Encuentra el objeto escondido',
    ageLabel: '4 – 10 años',
    color: Colors.blue.shade700,
    screenBuilder: (level) => HiddenObjectScreen(level: level),
  ),
];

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

    return Scaffold(
      backgroundColor: Colors.yellow.shade50,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: false,
        actions: [
          _ShopButton(),
          const SizedBox(width: 8),
        ],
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
                        cacheExtent: 1000,
                        itemCount: _kGameModes.length,
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 240,
                          childAspectRatio: 1.05,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemBuilder: (context, i) {
                          final modes = _kGameModes;
                          return _GameModeCard(data: modes[i]);
                        },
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

// ── Shop Button ────────────────────────────────────────────────────────────

class _ShopButton extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ShopButton> createState() => _ShopButtonState();
}

class _ShopButtonState extends ConsumerState<_ShopButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(activeProfileProvider);
    if (profile == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ShopScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.amber,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.amber.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 1),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut)),
              child: SvgPicture.asset(AppAssets.uiShop, width: 22, height: 22),
            ),
            const SizedBox(width: 6),
            Text(
              '${profile.coins}',
              style: TextStyle(color: Colors.purple.shade900, fontWeight: FontWeight.bold, fontSize: 16),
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

class _GameModeCard extends ConsumerStatefulWidget {
  final _GameModeDef data;
  const _GameModeCard({required this.data});

  @override
  ConsumerState<_GameModeCard> createState() => _GameModeCardState();
}

class _GameModeCardState extends ConsumerState<_GameModeCard>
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
          final isMultiplayer = ref.read(isMultiplayerModeProvider);
          final currentTurn = ref.read(currentPlayerTurnProvider);
          final profiles = ref.read(profilesProvider);
          final activeProfile = ref.read(activeProfileProvider);
          final currentProfile = isMultiplayer
              ? (profiles.isNotEmpty ? profiles[currentTurn] : null)
              : activeProfile;
          
          final int level = currentProfile?.unlockedLevels[d.id] ?? 1;
          
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => d.screenBuilder(level)));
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
