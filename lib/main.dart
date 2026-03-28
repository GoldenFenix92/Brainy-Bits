import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'providers/app_state_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/sound_manager.dart';

import 'dart:ui' as ui;

void applyDeviceOrientation() {
  final view = ui.PlatformDispatcher.instance.implicitView;
  if (view == null) return;
  
  final double shortestSide = view.physicalSize.shortestSide / view.devicePixelRatio;
  if (shortestSide == 0) return; // Wait until view is initialized
  
  if (shortestSide < 600) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  } else {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
}

void main() async {
  // Asegura que los bindings de Flutter estén inicializados antes de SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa SharedPreferences de forma asíncrona
  final prefs = await SharedPreferences.getInstance();
  
  // Orientación responsiva (restringir a portrait en móviles)
  applyDeviceOrientation();

  runApp(
    ProviderScope(
      overrides: [
        // Proveemos la instancia síncrona de SharedPreferences al provider
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const BrainyBitsApp(),
    ),
  );
}

class BrainyBitsApp extends ConsumerStatefulWidget {
  const BrainyBitsApp({super.key});

  @override
  ConsumerState<BrainyBitsApp> createState() => _BrainyBitsAppState();
}

class _BrainyBitsAppState extends ConsumerState<BrainyBitsApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-aplicar orientación al volver de background o de otras activities
      applyDeviceOrientation();
      ref.read(bgmProvider.notifier).resumeApp();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.detached) {
      ref.read(bgmProvider.notifier).pauseApp();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sincronizar el volumen de efectos con el Manager
    final sfxVol = ref.watch(sfxProvider);
    SoundManager.setVolume(sfxVol);

    // Inicializar música de fondo
    ref.watch(bgmProvider);

    return MaterialApp(
      title: 'BrainyBits',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        fontFamily: 'Roboto', // Puedes cambiarlo a una fuente más infantil luego
      ),
      home: const SplashScreen(),
    );
  }
}
