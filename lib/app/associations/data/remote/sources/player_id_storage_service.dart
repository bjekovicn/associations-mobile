import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// The random ID of this phone's player, sent to the server with every request.
@lazySingleton
class PlayerIdStorageService {
  static const String _uuidKey = 'uuid';

  final SharedPreferences _prefs;

  PlayerIdStorageService(this._prefs);

  /// Creates the ID at the first start.
  Future<void> init() async {
    if (!_prefs.containsKey(_uuidKey)) {
      await _prefs.setString(_uuidKey, const Uuid().v4());
    }
  }

  String get userUuid => _prefs.getString(_uuidKey)!;
}
