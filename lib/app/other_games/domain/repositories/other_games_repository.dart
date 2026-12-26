/// The card on the home screen that recommends our other game, Train Switcher.
abstract class OtherGamesRepository {
  /// The other game exists only on Google Play, so only for Android.
  bool get isAvailable;

  /// The player closed the card: never show it again on this phone.
  bool get cardClosed;

  Future<void> closeCard();

  /// Opens the game on Google Play. False when nothing could open it.
  Future<bool> openStore();
}
