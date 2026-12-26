import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers that the player closed the card of the other game.
@lazySingleton
class OtherGamesLocalService {
  static const String _cardClosedKey = 'train_switcher_card_closed';

  final SharedPreferences _prefs;

  OtherGamesLocalService(this._prefs);

  bool get cardClosed => _prefs.getBool(_cardClosedKey) ?? false;

  Future<void> setCardClosed(bool value) =>
      _prefs.setBool(_cardClosedKey, value);
}
