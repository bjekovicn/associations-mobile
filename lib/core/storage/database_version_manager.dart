import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@lazySingleton
class DatabaseVersionManager {
  final SharedPreferences _prefs;

  // ignore: constant_identifier_names
  static const int CURRENT_DATA_VERSION = 1;
  static const String _keyDataVersion = 'data_version';
  static const String _keyDatabaseSeeded = 'database_seeded';

  DatabaseVersionManager(this._prefs);

  int getCurrentVersion() {
    return _prefs.getInt(_keyDataVersion) ?? 0;
  }

  Future<void> setCurrentVersion(int version) async {
    await _prefs.setInt(_keyDataVersion, version);
  }

  bool isDatabaseSeeded() {
    return _prefs.getBool(_keyDatabaseSeeded) ?? false;
  }

  Future<void> markDatabaseSeeded() async {
    await _prefs.setBool(_keyDatabaseSeeded, true);
  }

  bool needsDataUpdate() {
    return getCurrentVersion() < CURRENT_DATA_VERSION;
  }

  Future<void> resetAllFlags() async {
    await _prefs.remove(_keyDataVersion);
    await _prefs.remove(_keyDatabaseSeeded);
  }
}
