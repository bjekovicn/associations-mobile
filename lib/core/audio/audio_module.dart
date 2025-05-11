import 'dart:developer';

import 'package:injectable/injectable.dart';
import 'package:audioplayers/audioplayers.dart';

@lazySingleton
class SoundPlayerService {
  final _wrongPlayer = AudioPlayer();
  final _swipePlayer = AudioPlayer();
  final _correctPlayer = AudioPlayer();

  Future<void> playCorrect() async {
    try {
      await _correctPlayer.play(AssetSource('sounds/correct.mp3'));
    } catch (e) {
      log('Error playing correct sound: $e');
    }
  }

  Future<void> playIncorrect() async {
    try {
      await _wrongPlayer.play(AssetSource('sounds/incorrect.mp3'));
    } catch (e) {
      log('Error playing incorrect sound: $e');
    }
  }

  Future<void> playSwipe() async {
    try {
      await _swipePlayer.play(AssetSource('sounds/swipe.mp3'));
    } catch (e) {
      log('Error playing swipe sound: $e');
    }
  }

  @disposeMethod
  void dispose() {
    _correctPlayer.dispose();
    _wrongPlayer.dispose();
    _swipePlayer.dispose();
  }
}
