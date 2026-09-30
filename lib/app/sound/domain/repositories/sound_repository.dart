abstract class SoundRepository {
  /// Plays the sound effect only if the user has sound enabled.
  Future<void> playSwipe();
  Future<void> playCorrect();
  Future<void> playIncorrect();
}
