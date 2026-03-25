import 'package:audioplayers/audioplayers.dart';

class SoundManager {
  static final AudioPlayer _player = AudioPlayer();
  static double _volume = 1.0;

  static void setVolume(double vol) {
    _volume = vol;
    _player.setVolume(vol);
    _player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );
  }

  static Future<void> playSuccess() async {
    await _player.stop();
    await _player.play(AssetSource('audio/success.wav'), volume: _volume);
  }

  static Future<void> playError() async {
    await _player.stop();
    await _player.play(AssetSource('audio/error.wav'), volume: _volume);
  }

  static Future<void> playGameOver() async {
    await _player.stop();
    await _player.play(AssetSource('audio/game_over.wav'), volume: _volume);
  }

  static Future<void> playLevelComplete() async {
    await _player.stop();
    await _player.play(AssetSource('audio/game_success.wav'), volume: _volume);
  }
}
