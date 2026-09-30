abstract class SettingsRepository {
  String get userUuid;
  bool get useTilt;
  bool get useSound;
  bool get showDescription;
  String get language;

  /// Emits the new language code every time the language changes.
  Stream<String> get languageChanges;

  int get gamesPlayed;
  bool get gameReviewed;
  bool get reviewPromptAttempted;

  Future<void> setTilt(bool value);
  Future<void> setSound(bool value);
  Future<void> setShowDescription(bool value);
  Future<void> setGamesPlayed(int value);
  Future<void> setGameReviewed(bool value);
  Future<void> setReviewPromptAttempted(bool value);

  /// Switches the app language and reseeds the local data for it.
  Future<void> changeLanguage(String language);
}
