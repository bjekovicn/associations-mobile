import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/core/config/supported_languages.dart';

@module
abstract class SharedPreferencesModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
}

@lazySingleton
class SharedPreferencesService {
  static const String _languageKey = 'language';
  static const String _showDescriptionKey = 'show_description';
  static const String _languageManuallySelectedKey =
      'language_manually_selected';
  static const String _databaseSeededKey = 'database_seeded';
  static const String _seededLanguageKey = 'seeded_language';
  static const String _gameReviewedKey = 'game_reviewed';
  static const String _gamesPlayedKey = 'games_played';
  static const String _reviewPromptAttemptedKey = 'review_prompt_attempted';

  final SharedPreferences _prefs;

  late bool _useTilt;
  late String _userUuid;
  late bool _useSound;
  late bool _showDescription;
  late int _gamesPlayed;
  late bool _gameReviewed;
  late bool _reviewPromptAttempted;
  late String _language;
  late ValueNotifier<String> _languageNotifier;

  SharedPreferencesService(this._prefs);

  Future<void> init() async {
    if (!_prefs.containsKey('uuid')) {
      await _prefs.setString('uuid', const Uuid().v4());
    }
    if (!_prefs.containsKey('tilt')) {
      await _prefs.setBool('tilt', false);
    }

    if (!_prefs.containsKey('sound')) {
      await _prefs.setBool('sound', true);
    }

    if (!_prefs.containsKey(_showDescriptionKey)) {
      await _prefs.setBool(_showDescriptionKey, true);
    }

    if (!_prefs.containsKey(_gameReviewedKey)) {
      await _prefs.setBool(_gameReviewedKey, false);
    }

    if (!_prefs.containsKey(_gamesPlayedKey)) {
      await _prefs.setInt(_gamesPlayedKey, 0);
    }

    if (!_prefs.containsKey(_reviewPromptAttemptedKey)) {
      await _prefs.setBool(_reviewPromptAttemptedKey, false);
    }

    final hadStoredLanguage = _prefs.containsKey(_languageKey);
    if (!hadStoredLanguage) {
      await _prefs.setString(_languageKey, _getDefaultStoredLanguage());
    }

    if (!_prefs.containsKey(_languageManuallySelectedKey)) {
      await _prefs.setBool(
        _languageManuallySelectedKey,
        _shouldLockLegacyLanguageSelection(hadStoredLanguage),
      );
    }

    _userUuid = _prefs.getString('uuid')!;
    _useTilt = _prefs.getBool('tilt')!;
    _useSound = _prefs.getBool('sound')!;
    _showDescription = _prefs.getBool(_showDescriptionKey)!;
    _gamesPlayed = _prefs.getInt(_gamesPlayedKey)!;
    _gameReviewed = _prefs.getBool(_gameReviewedKey)!;
    _reviewPromptAttempted = _prefs.getBool(_reviewPromptAttemptedKey)!;
    _language = _normalizeLanguage(_prefs.getString(_languageKey));
    _languageNotifier = ValueNotifier<String>(_language);
  }

  String get userUuid => _userUuid;
  bool get useTilt => _useTilt;
  bool get useSound => _useSound;
  bool get showDescription => _showDescription;
  int get gamesPlayed => _gamesPlayed;
  bool get gameReviewed => _gameReviewed;
  bool get reviewPromptAttempted => _reviewPromptAttempted;
  String get language => _language;
  ValueNotifier<String> get languageNotifier => _languageNotifier;

  Future<void> setTilt(bool value) async {
    _useTilt = value;
    await _prefs.setBool('tilt', value);
  }

  Future<void> setSound(bool value) async {
    _useSound = value;
    await _prefs.setBool('sound', value);
  }

  Future<void> setShowDescription(bool value) async {
    _showDescription = value;
    await _prefs.setBool(_showDescriptionKey, value);
  }

  Future<void> setGamesPlayed(int value) async {
    _gamesPlayed = value;
    await _prefs.setInt(_gamesPlayedKey, value);
  }

  Future<void> setGameReviewed(bool value) async {
    _gameReviewed = value;
    await _prefs.setBool(_gameReviewedKey, value);
  }

  Future<void> setReviewPromptAttempted(bool value) async {
    _reviewPromptAttempted = value;
    await _prefs.setBool(_reviewPromptAttemptedKey, value);
  }

  Future<void> setLanguage(String value) async {
    final normalizedLanguage = _normalizeLanguage(value);
    _language = normalizedLanguage;
    _languageNotifier.value = normalizedLanguage;
    await _prefs.setString(_languageKey, normalizedLanguage);
    await _prefs.setBool(_languageManuallySelectedKey, true);
  }

  String _getInitialLanguage() {
    final deviceLanguage = PlatformDispatcher.instance.locales.isNotEmpty
        ? PlatformDispatcher.instance.locales.first.languageCode
        : PlatformDispatcher.instance.locale.languageCode;

    return _normalizeLanguage(deviceLanguage);
  }

  String _normalizeLanguage(String? language) {
    return SupportedLanguage.normalize(language);
  }

  String _getDefaultStoredLanguage() {
    final seededLanguage = _prefs.getString(_seededLanguageKey);
    if (seededLanguage != null) {
      return _normalizeLanguage(seededLanguage);
    }

    final isLegacySeededInstall = _prefs.getBool(_databaseSeededKey) ?? false;
    if (isLegacySeededInstall) {
      return 'sr';
    }

    return _getInitialLanguage();
  }

  bool _shouldLockLegacyLanguageSelection(bool hadStoredLanguage) {
    if (hadStoredLanguage) {
      return _prefs.getBool(_languageManuallySelectedKey) ?? false;
    }

    return _prefs.getBool(_databaseSeededKey) ?? false;
  }
}
