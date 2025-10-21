import 'package:audioplayers/audioplayers.dart';

/// Service for handling audio playback in the timer application.
class AudioService {
  AudioService._();
  static final AudioService _instance = AudioService._();
  static AudioService get instance => _instance;

  final _player = AudioPlayer();

  /// Plays the timer completion sound.
  Future<void> playTimerComplete() async {
    try {
      await _player.play(AssetSource('audio/pokemonbattle.mp3'));
    } catch (_) {
      // ignore playback errors to avoid crashing the app
    }
  }

  /// Stops any currently playing audio.
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  /// Returns true if the player is currently playing audio.
  bool get isPlaying => _player.state == PlayerState.playing;

  /// Disposes of the audio player resources.
  void dispose() {
    _player.dispose();
  }
}
