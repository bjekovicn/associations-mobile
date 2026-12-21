/// The words and categories that ship with the app, copied into the local
/// database for one language at a time.
abstract class SeedRepository {
  /// Brings the database up to date for [language]: the first copy, a newer
  /// version of the data or another language. Keeps the player's progress.
  Future<void> initialize({required String language});

  /// Replaces words and categories with those of [language] and drops progress
  /// on words that no longer exist in it.
  Future<void> replaceData({required String language});

  /// Remembers that the database holds the newest data for [language].
  Future<void> markSeeded({required String language});
}
