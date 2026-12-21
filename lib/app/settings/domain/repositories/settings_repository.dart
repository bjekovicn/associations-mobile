abstract class SettingsRepository {
  bool get useTilt;
  bool get useSound;
  bool get showDescription;
  String get language;

  /// Emits the new language code every time the language changes.
  Stream<String> get languageChanges;

  Future<void> setTilt(bool value);
  Future<void> setSound(bool value);
  Future<void> setShowDescription(bool value);

  /// Stores the language only. The app switches it with `ChangeLanguage`, which
  /// also replaces the words.
  Future<void> setLanguage(String language);
}
