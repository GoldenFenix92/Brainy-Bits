import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../widgets/coin_drop_overlay.dart';

// Proveedor base para SharedPreferences
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Se sobrescribe en el main.dart');
});

// Proveedor para manejar y persistir la lista de perfiles
final profilesProvider = StateNotifierProvider<ProfilesNotifier, List<Profile>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ProfilesNotifier(prefs);
});

class ProfilesNotifier extends StateNotifier<List<Profile>> {
  final SharedPreferences prefs;

  ProfilesNotifier(this.prefs) : super([]) {
    _loadProfiles();
  }

  void _loadProfiles() {
    final profilesJson = prefs.getStringList('profiles') ?? [];
    state = profilesJson.map((p) => Profile.fromJson(p)).toList();
  }

  void _saveProfiles(List<Profile> profiles) {
    final profilesJson = profiles.map((p) => p.toJson()).toList();
    prefs.setStringList('profiles', profilesJson);
  }

  void addProfile(Profile profile) {
    if (state.length >= 2) {
      throw Exception('Límite máximo de 2 perfiles alcanzado.');
    }
    state = [...state, profile];
    _saveProfiles(state);
  }

  void updateProfile(Profile updatedProfile) {
    state = [
      for (final p in state)
        if (p.id == updatedProfile.id) updatedProfile else p
    ];
    _saveProfiles(state);
  }

  void updateScore(String profileId, int addedScore) {
    state = [
      for (final p in state)
        if (p.id == profileId) p.copyWith(score: p.score + addedScore) else p
    ];
    _saveProfiles(state);
  }

  void addCoins(String profileId, int amount) {
    state = [
      for (final p in state)
        if (p.id == profileId) p.copyWith(coins: p.coins + amount) else p
    ];
    _saveProfiles(state);
  }

  bool buyItem(String profileId, String itemId, int cost, int quantity) {
    bool success = false;
    state = [
      for (final p in state)
        if (p.id == profileId)
          if (p.coins >= cost)
            () {
              success = true;
              final newInventory = Map<String, int>.from(p.inventory);
              newInventory[itemId] = (newInventory[itemId] ?? 0) + quantity;
              return p.copyWith(coins: p.coins - cost, inventory: newInventory);
            }()
          else
            p
        else
          p
    ];
    if (success) _saveProfiles(state);
    return success;
  }

  bool useItem(String profileId, String itemId) {
    bool success = false;
    state = [
      for (final p in state)
        if (p.id == profileId)
          if ((p.inventory[itemId] ?? 0) > 0)
            () {
              success = true;
              final newInventory = Map<String, int>.from(p.inventory);
              newInventory[itemId] = newInventory[itemId]! - 1;
              return p.copyWith(inventory: newInventory);
            }()
          else
            p
        else
          p
    ];
    if (success) _saveProfiles(state);
    return success;
  }

  void resetScore(String profileId) {
    state = [
      for (final p in state)
        if (p.id == profileId) p.copyWith(score: 0, coins: 0) else p
    ];
    _saveProfiles(state);
  }

  void updateMaxLevel(String profileId, String gameId, int level) {
    state = [
      for (final p in state)
        if (p.id == profileId)
          p.copyWith(
            unlockedLevels: {
              ...p.unlockedLevels,
              gameId: (p.unlockedLevels[gameId] ?? 1) < level ? level : p.unlockedLevels[gameId]!,
            },
          )
        else
          p
    ];
    _saveProfiles(state);
  }

  void markTutorialShown(String profileId, String gameId) {
    state = [
      for (final p in state)
        if (p.id == profileId)
          p.copyWith(
            tutorialsShown: {
              ...p.tutorialsShown,
              gameId: true,
            },
          )
        else
          p
    ];
    _saveProfiles(state);
  }

  void deleteProfile(String profileId) {
    state = state.where((p) => p.id != profileId).toList();
    _saveProfiles(state);
  }
}

// Proveedor para mantener el perfil del niño que está jugando actualmente
final activeProfileProvider = StateProvider<Profile?>((ref) => null);

// Proveedores para el Modo Multi-jugador
final isMultiplayerModeProvider = StateProvider<bool>((ref) => false);
final currentPlayerTurnProvider = StateProvider<int>((ref) => 0); // 0 = Player 1, 1 = Player 2
final player1ScoreProvider = StateProvider<int>((ref) => 0);
final player2ScoreProvider = StateProvider<int>((ref) => 0);

// Proveedor para conocer si hay un poder que el jugador desea activar
final activePowerUpProvider = StateProvider<String?>((ref) => null);

// Proveedor para rastrear aciertos y generar dropeos
final gameStreakProvider = StateNotifierProvider<GameStreakNotifier, int>((ref) {
  return GameStreakNotifier(ref);
});

class GameStreakNotifier extends StateNotifier<int> {
  final Ref ref;

  GameStreakNotifier(this.ref) : super(0);

  void addHit(BuildContext context) {
    state++;
    if (state == 3) {
      _triggerDrop(context, 3, 'bronze');
    } else if (state == 5) {
      _triggerDrop(context, 5, 'silver');
    } else if (state == 10) {
      _triggerDrop(context, 10, 'gold');
      state = 0; // Reinicia tras el oro
    }
  }

  void resetStreak() {
    state = 0;
  }

  void _triggerDrop(BuildContext context, int amount, String coinType) {
    CoinDropOverlay.show(context, ref, amount: amount, coinType: coinType);
  }
}

// Proveedor para controlar el volumen de la música de fondo
final bgmProvider = StateNotifierProvider<BgmNotifier, double>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return BgmNotifier(prefs);
});

class BgmNotifier extends StateNotifier<double> {
  final SharedPreferences prefs;
  final AudioPlayer _player = AudioPlayer();
  bool _isMuted = false;
  double _lastVolume = 0.8;
  
  BgmNotifier(this.prefs) : super(0.8) {
    _init();
  }

  void _init() async {
    try {
      final vol = prefs.getDouble('bgm_volume') ?? 0.8;
      _isMuted = prefs.getBool('bgm_muted') ?? false;
      _lastVolume = vol;
      
      state = _isMuted ? 0.0 : vol;

      // Configuración especifica para música
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      );

      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(state);
      await _player.play(AssetSource('audio/bgm.mp3'));
    } catch (e) {
      debugPrint('Error reproduciendo audio: $e');
    }
  }

  void setVolume(double volume) async {
    _isMuted = false;
    _lastVolume = volume > 0 ? volume : 0.5;
    state = volume;
    await prefs.setDouble('bgm_volume', volume);
    await prefs.setBool('bgm_muted', false);
    await _player.setVolume(volume);
  }

  void toggleMute() async {
    _isMuted = !_isMuted;
    state = _isMuted ? 0.0 : _lastVolume;
    await prefs.setBool('bgm_muted', _isMuted);
    await _player.setVolume(state);
  }

  void pauseApp() async {
    await _player.pause();
  }

  void resumeApp() async {
    // Solo resumimos si no estaba muteado (state > 0)
    if (state > 0) {
      await _player.resume();
    }
  }

  bool get isMuted => _isMuted;
}

// Proveedor para controlar el volumen de los efectos de sonido (SFX)
final sfxProvider = StateNotifierProvider<SfxNotifier, double>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SfxNotifier(prefs);
});

class SfxNotifier extends StateNotifier<double> {
  final SharedPreferences prefs;
  bool _isMuted = false;
  double _lastVolume = 1.0;

  SfxNotifier(this.prefs) : super(1.0) {
    _init();
  }

  void _init() {
    final vol = prefs.getDouble('sfx_volume') ?? 1.0;
    _isMuted = prefs.getBool('sfx_muted') ?? false;
    _lastVolume = vol;
    state = _isMuted ? 0.0 : vol;
  }

  Future<void> setVolume(double volume) async {
    _isMuted = false;
    _lastVolume = volume > 0 ? volume : 1.0;
    state = volume;
    await prefs.setDouble('sfx_volume', volume);
    await prefs.setBool('sfx_muted', false);
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    state = _isMuted ? 0.0 : _lastVolume;
    await prefs.setBool('sfx_muted', _isMuted);
  }

  Future<void> playIndependentSfx(String assetPath) async {
    if (_isMuted || state == 0.0) return;
    try {
      final player = AudioPlayer();
      await player.setAudioContext(AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: false,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceSonification,
          audioFocus: AndroidAudioFocus.none, // Crucial para no detener la música de fondo
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.ambient, // Mezcla con el audio actual en iOS
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
      ));
      await player.setVolume(state);
      await player.play(AssetSource(assetPath));
      player.onPlayerComplete.listen((_) => player.dispose());
    } catch (e) {
      debugPrint('Error reproduciendo SFX independiente: $e');
    }
  }

  bool get isMuted => _isMuted;
}

