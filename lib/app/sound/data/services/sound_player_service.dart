import 'dart:developer';
import 'package:audioplayers/audioplayers.dart';
import 'package:injectable/injectable.dart';

/// Short sound effects.
///
/// Players use `PlayerMode.lowLatency` (Android SoundPool) instead of
/// MediaPlayer. On some devices MediaPlayer crashed the app when a sound
/// finished (`IllegalStateException` in `prepareAsync` from `onCompletion`),
/// and that exception is thrown in native code, so Dart cannot catch it.
///
/// Each sound is loaded once. Every play is `stop` then `resume`, with
/// `ReleaseMode.stop`, so SoundPool starts from the beginning.
@lazySingleton
class SoundPlayerService {
  final _wrongPlayer = AudioPlayer();
  final _swipePlayer = AudioPlayer();
  final _correctPlayer = AudioPlayer();

  final Map<AudioPlayer, Future<void>> _ready = {};

  Future<void> playCorrect() => _play(_correctPlayer, 'sounds/correct.mp3');

  Future<void> playIncorrect() => _play(_wrongPlayer, 'sounds/incorrect.mp3');

  Future<void> playSwipe() => _play(_swipePlayer, 'sounds/swipe.mp3');

  Future<void> _play(AudioPlayer player, String asset) async {
    try {
      await (_ready[player] ??= _prepare(player, asset));
      await player.stop();
      await player.resume();
    } catch (e) {
      _ready.remove(player);
      log('Error playing $asset: $e');
    }
  }

  Future<void> _prepare(AudioPlayer player, String asset) async {
    await player.setPlayerMode(PlayerMode.lowLatency);
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(AssetSource(asset));
  }

  @disposeMethod
  void dispose() {
    _correctPlayer.dispose();
    _wrongPlayer.dispose();
    _swipePlayer.dispose();
  }
}
