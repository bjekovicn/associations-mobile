/// Short sound effects. The caller checks whether the player has sound on.
abstract class SoundRepository {
  Future<void> playSwipe();
  Future<void> playCorrect();
  Future<void> playIncorrect();
}
