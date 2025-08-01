import 'package:uuid/uuid.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class SharedPreferencesModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
}

@lazySingleton
class SharedPreferencesService {
  final SharedPreferences _prefs;

  late bool _useTilt;
  late String _userUuid;
  late bool _useSound;
  late int _gamesPlayed;
  late bool _gameReviewed;

  SharedPreferencesService(this._prefs);

  Future<void> init() async {
    if (!_prefs.containsKey('uuid')) {
      await _prefs.setString('uuid', const Uuid().v4());
    }
    if (!_prefs.containsKey('tilt')) {
      await _prefs.setBool('tilt', true);
    }

    if (!_prefs.containsKey('sound')) {
      await _prefs.setBool('sound', true);
    }

    if (!_prefs.containsKey('game_reviewed')) {
      await _prefs.setBool('game_reviewed', false);
    }

    if (!_prefs.containsKey('games_played')) {
      await _prefs.setInt('games_played', 0);
    }

    _userUuid = _prefs.getString('uuid')!;
    _useTilt = _prefs.getBool('tilt')!;
    _useSound = _prefs.getBool('sound')!;
    _gamesPlayed = _prefs.getInt('games_played')!;
    _gameReviewed = _prefs.getBool('game_reviewed')!;
  }

  String get userUuid => _userUuid;
  bool get useTilt => _useTilt;
  bool get useSound => _useSound;
  int get gamesPlayed => _gamesPlayed;
  bool get gameReviewed => _gameReviewed;

  Future<void> setTilt(bool value) async {
    _useTilt = value;
    await _prefs.setBool('tilt', value);
  }

  Future<void> setSound(bool value) async {
    _useSound = value;
    await _prefs.setBool('sound', value);
  }

  Future<void> setGamesPlayed(int value) async {
    _gamesPlayed = value;
    await _prefs.setInt('games_played', value);
  }

  Future<void> setGameReviewed(bool value) async {
    _gameReviewed = value;
    await _prefs.setBool('game_reviewed', value);
  }
}
