import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the player was already asked about rating the app.
@lazySingleton
class ReviewStorageService {
  static const String _gameReviewedKey = 'game_reviewed';
  static const String _reviewPromptAttemptedKey = 'review_prompt_attempted';

  final SharedPreferences _prefs;

  ReviewStorageService(this._prefs);

  /// Writes the defaults at the first start.
  Future<void> init() async {
    if (!_prefs.containsKey(_gameReviewedKey)) {
      await _prefs.setBool(_gameReviewedKey, false);
    }

    if (!_prefs.containsKey(_reviewPromptAttemptedKey)) {
      await _prefs.setBool(_reviewPromptAttemptedKey, false);
    }
  }

  bool get gameReviewed => _prefs.getBool(_gameReviewedKey)!;

  Future<void> setGameReviewed(bool value) =>
      _prefs.setBool(_gameReviewedKey, value);

  bool get reviewPromptAttempted => _prefs.getBool(_reviewPromptAttemptedKey)!;

  Future<void> setReviewPromptAttempted(bool value) =>
      _prefs.setBool(_reviewPromptAttemptedKey, value);
}
