import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How much was played on this phone.
@lazySingleton
class StatsStorageService {
  static const String _gamesPlayedKey = 'games_played';

  final SharedPreferences _prefs;

  StatsStorageService(this._prefs);

  /// Writes the defaults at the first start.
  Future<void> init() async {
    if (!_prefs.containsKey(_gamesPlayedKey)) {
      await _prefs.setInt(_gamesPlayedKey, 0);
    }
  }

  int get gamesPlayed => _prefs.getInt(_gamesPlayedKey)!;

  Future<void> setGamesPlayed(int value) =>
      _prefs.setInt(_gamesPlayedKey, value);
}
