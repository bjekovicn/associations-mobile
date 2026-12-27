/// Which categories the player opened with a rewarded ad, and until when.
/// Category ids differ between languages, so unlocks are kept per language.
abstract class UnlocksRepository {
  /// When the last unlock of the category ends, or null if there was none.
  DateTime? unlockedUntil(int categoryId, {required String language});

  Future<void> unlock(
    int categoryId, {
    required String language,
    required DateTime until,
  });
}
