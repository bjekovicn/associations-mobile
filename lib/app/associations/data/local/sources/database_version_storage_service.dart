import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@lazySingleton
class DatabaseVersionStorageService {
  final SharedPreferences _prefs;

  // ignore: constant_identifier_names
  static const int CURRENT_DATA_VERSION = 7;
  static const String _keyDataVersion = 'data_version';
  static const String _keyDatabaseSeeded = 'database_seeded';
  static const String _keySeededLanguage = 'seeded_language';

  DatabaseVersionStorageService(this._prefs);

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

  String? getSeededLanguage() {
    return _prefs.getString(_keySeededLanguage);
  }

  Future<void> setSeededLanguage(String language) async {
    await _prefs.setString(_keySeededLanguage, language);
  }

  bool needsLanguageReseed(String currentLanguage) {
    final seeded = getSeededLanguage();
    return seeded != null && seeded != currentLanguage;
  }

  bool needsDataUpdate() {
    return getCurrentVersion() < CURRENT_DATA_VERSION;
  }

  Future<void> resetAllFlags() async {
    await _prefs.remove(_keyDataVersion);
    await _prefs.remove(_keyDatabaseSeeded);
    await _prefs.remove(_keySeededLanguage);
  }
}
