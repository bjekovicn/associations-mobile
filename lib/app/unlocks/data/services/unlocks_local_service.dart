import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the end of every unlock on the phone.
@lazySingleton
class UnlocksLocalService {
  final SharedPreferences _prefs;

  UnlocksLocalService(this._prefs);

  static String _key(String language, int categoryId) =>
      'category_unlocked_until_${language}_$categoryId';

  int? unlockedUntilMs(String language, int categoryId) =>
      _prefs.getInt(_key(language, categoryId));

  Future<void> setUnlockedUntilMs(
    String language,
    int categoryId,
    int value,
  ) =>
      _prefs.setInt(_key(language, categoryId), value);
}
